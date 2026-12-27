// Runs the parts of the automatic player side by side, each like a new visitor of the page.
// The second day opens the browser again and has to find the save of the first one.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { dropProfile, launch, newProfile, serve, sleep } from "./chrome.mjs";

const [folder, pictures, only] = process.argv.slice(2);
const VISITS = [["dzien1", "dzien2", "bazar", "album1", "album2"], ["dzien1_tip"], ["warianty"], ["drogi"], ["mysz"]];
// Software WebGL: render at scene changes and checks instead of every physics step.
const software = process.env.BABCIA_SOFTWARE === "1";
const LIMIT = software ? 600 : 170;

async function answer(page, request) {
	const [verb, ...rest] = request.split(" ");
	if (verb === "zdjecie") await page.picture(join(pictures, rest[0] + ".png"));
	else if (verb === "klawisz") await page.key(rest[0]);
	else if (verb === "klik") await page.click(+rest[0], +rest[1]);
	else if (verb === "ruch") for (let i = 0; i <= 8; i++) { await page.mouse("mouseMoved", 500 + (rest[0] / 8) * i, 360); await sleep(30); }
	else if (request === "zwolnij mysz") await page.run("document.exitPointerLock()");
	else if (request === "zabron mysz") await page.run("window._lock = Element.prototype.requestPointerLock; Element.prototype.requestPointerLock = () => Promise.reject(new Error('udawana odmowa')); 1");
	else if (request === "pozwol mysz") await page.run("Element.prototype.requestPointerLock = window._lock; 1");
	else throw new Error(`Nieznana prośba: ${request}`);
	await page.run("window.prosba = null");
}

async function play(site, profile, part) {
	const flags = part === "mysz" ? [] : ["--fixed-fps", "60"];
	if (software && part !== "mysz") flags.push("--disable-render-loop");
	const args = JSON.stringify([...flags, "--", "73", part]);
	writeFileSync(join(folder, `${part}.html`), readFileSync(join(folder, "index.html"), "utf8").replace('"args":[]', `"args":${args}`));
	const begin = Date.now();
	const page = await launch(site.url + part + ".html", { profile, fast: part !== "mysz" });
	let start = 0;
	const finished = () => page.log.find(({ line }) => /^KONIEC/.test(line));
	try {
		while (!finished() && Date.now() - begin < LIMIT * 1000) {
			const [ready, request] = await page.run("[document.readyState === 'complete' && !document.getElementById('status'), window.prosba ?? null]", part !== "mysz");
			if (ready && !start) start = Date.now() - begin;
			if (request) await answer(page, request);
			await sleep(40);
		}
	} catch (error) {
		page.log.push({ type: "error", line: `ERROR: ${error.message}` });
	}
	await sleep(300);
	await page.close();
	// Whatever the engine says while it shuts down is no concern: a player just closes the page.
	page.log.splice(page.log.indexOf(finished()) + 1 || page.log.length);
	page.log = page.log.filter(({ line }) => !line.startsWith("Error: udawana odmowa"));
	const good = finished()?.line === "KONIEC 0" && !page.log.some(({ line, type }) => type === "exception" || /SCRIPT ERROR/.test(line));
	const seen = new Set();
	const shown = page.log.filter(({ line, type }) => type === "exception" || /^(OK|Po |KONIEC|SCRIPT ERROR|ERROR: \D|USER ERROR|OpenGL)/.test(line))
		.filter(({ line }) => !seen.has(line) && seen.add(line));
	console.log([`== ${part}: ${good ? "dobrze" : "ŹLE"}, obraz po ${(start / 1000).toFixed(1)} s, całość ${((Date.now() - begin) / 1000).toFixed(0)} s`,
		...shown.map(({ line }) => "   " + line.slice(0, 200))].join("\n"));
	return good;
}

const site = await serve(folder);
async function runVisit(visit) {
	const profile = newProfile();
	try {
		for (const part of visit) if (!(await play(site, profile, part))) return false;
		return true;
	} finally {
		await dropProfile(profile);
	}
}

// SwiftShader needs too much memory to run five complete WebGL games at once.
const visits = VISITS.filter((visit) => !only || visit.includes(only));
const results = [];
if (software) {
	for (const visit of visits) results.push(await runVisit(visit));
} else {
	results.push(...await Promise.all(visits.map(runVisit)));
}
site.close();
process.exit(results.every(Boolean) ? 0 : 1);
