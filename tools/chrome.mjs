// A real Chrome without a window: muted, with an empty profile, driven by true input events.
import { spawn } from "node:child_process";
import { createReadStream, existsSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { extname, join, normalize } from "node:path";

const PLACES = [process.env.CHROME, "C:/Program Files/Google/Chrome/Application/chrome.exe",
	"C:/Program Files (x86)/Google/Chrome/Application/chrome.exe", "/usr/bin/google-chrome", "/usr/bin/chromium",
	"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"];
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm", ".png": "image/png" };

export const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

/** Serves one folder on a free local port. */
export async function serve(folder) {
	const server = createServer((request, response) => {
		const path = join(folder, normalize(decodeURIComponent(new URL(request.url, "http://x").pathname)).replace(/[\\/]$/, "/index.html"));
		if (!existsSync(path) || !statSync(path).isFile()) return response.writeHead(404).end();
		response.writeHead(200, { "Content-Type": TYPES[extname(path)] ?? "application/octet-stream" });
		createReadStream(path).pipe(response);
	});
	await new Promise((ready) => server.listen(0, "127.0.0.1", ready));
	return { url: `http://localhost:${server.address().port}/`, close: () => { server.closeAllConnections(); server.close(); } };
}

export const newProfile = () => mkdtempSync(join(tmpdir(), "babcia-chrome-"));
export async function dropProfile(profile) {
	for (let i = 0; i < 20; i++) {
		try { return rmSync(profile, { recursive: true, force: true }); } catch { await sleep(250); }
	}
}

export async function launch(url, { profile, size = [1280, 720], fast = false } = {}) {
	const program = PLACES.find((path) => path && existsSync(path));
	if (!program) throw new Error("Brak Chrome. Podaj ścieżkę w zmiennej CHROME.");
	const flags = ["--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profile}`, `--window-size=${size}`, "--mute-audio",
		"--no-first-run", "--no-default-browser-check", "--disable-extensions", "--disable-sync", "--hide-scrollbars", "--force-device-scale-factor=1"];
	if (process.platform === "win32") flags.push("--use-angle=d3d11");
	if (fast) flags.push("--disable-frame-rate-limit", "--disable-gpu-vsync");
	const portFile = join(profile, "DevToolsActivePort");
	rmSync(portFile, { force: true });
	const chrome = spawn(program, [...flags, "about:blank"], { stdio: "ignore" });
	const gone = new Promise((done) => chrome.on("exit", done));
	for (let i = 0; !existsSync(portFile) || !readFileSync(portFile, "utf8").includes("\n"); i++) {
		if (i > 200) throw new Error("Chrome nie wystartował");
		await sleep(50);
	}
	const port = readFileSync(portFile, "utf8").split("\n")[0];
	let target;
	while (!target) {
		target = (await (await fetch(`http://127.0.0.1:${port}/json/list`)).json()).find((tab) => tab.type === "page");
		if (!target) await sleep(50);
	}
	const socket = new WebSocket(target.webSocketDebuggerUrl);
	await new Promise((ready, failed) => { socket.onopen = ready; socket.onerror = failed; });
	const waiting = new Map();
	const log = [];
	let last = 0;
	socket.onmessage = ({ data }) => {
		const message = JSON.parse(data);
		if (message.id) {
			const [done, failed] = waiting.get(message.id);
			waiting.delete(message.id);
			message.error ? failed(new Error(message.error.message)) : done(message.result);
		} else if (message.method === "Runtime.consoleAPICalled") {
			const text = message.params.args.map((arg) => arg.value ?? arg.description ?? "").join(" ");
			log.push(...text.split("\n").map((line) => ({ type: message.params.type, line })));
		} else if (message.method === "Runtime.exceptionThrown") {
			const thrown = message.params.exceptionDetails;
			log.push({ type: "exception", line: thrown.exception?.description ?? thrown.text });
		}
	};
	const send = (method, params = {}) => new Promise((done, failed) => {
		waiting.set(++last, [done, failed]);
		socket.send(JSON.stringify({ id: last, method, params }));
	});
	await send("Runtime.enable");
	await send("Page.enable");
	await send("Page.navigate", { url });
	await send("Page.bringToFront"); // Otherwise Chrome refuses to hand over the mouse.

	const page = {
		log, send,
		/** With `touched` the page believes that somebody has just clicked in it. */
		async run(expression, touched = false) {
			const answer = await send("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true, userGesture: touched });
			if (answer.exceptionDetails) throw new Error(answer.exceptionDetails.exception?.description ?? answer.exceptionDetails.text);
			return answer.result.value;
		},
		async until(expression, seconds, what) {
			for (const end = Date.now() + seconds * 1000; Date.now() < end; await sleep(100)) if (await page.run(expression)) return;
			throw new Error(`Nie doczekano się: ${what}`);
		},
		async key(code, key = code, hold = 60) {
			const number = { Escape: 27, Enter: 13, Space: 32, ArrowDown: 40, ArrowUp: 38, Tab: 9 }[code] ?? code.replace("Key", "").charCodeAt(0);
			const event = { code, key, windowsVirtualKeyCode: number };
			await send("Input.dispatchKeyEvent", { type: "keyDown", ...event });
			await sleep(hold);
			await send("Input.dispatchKeyEvent", { type: "keyUp", ...event });
			await sleep(60);
		},
		async mouse(type, x, y, button = "none") {
			await send("Input.dispatchMouseEvent", { type, x, y, button, clickCount: type === "mouseMoved" ? 0 : 1 });
		},
		async click(x, y) {
			await page.mouse("mouseMoved", x, y);
			await sleep(60);
			await page.mouse("mousePressed", x, y, "left");
			await sleep(60);
			await page.mouse("mouseReleased", x, y, "left");
			await sleep(60);
		},
		async picture(path) {
			writeFileSync(path, Buffer.from((await send("Page.captureScreenshot", { format: "png" })).data, "base64"));
		},
		async close() {
			await Promise.race([send("Browser.close").catch(() => {}), gone, sleep(1200)]);
			await Promise.race([gone, sleep(5000)]);
			if (chrome.exitCode === null) chrome.kill();
		},
	};
	return page;
}
