extends Node
## The clock of the disco: 100 beats a minute, the same as music_disco. Everything that
## booms, flashes or swings in the courtyard asks it for the time.

const BEAT := 0.6
## How far from the beat a blow still counts as being on it.
const GRACE := 0.13

signal beat(number: int)

var time := 0.0
var running := false


func start() -> void:
	time = 0.0
	running = true


func stop() -> void:
	running = false


func _physics_process(delta: float) -> void:
	if not running:
		return
	var before := int(time / BEAT)
	time += delta
	if int(time / BEAT) != before:
		beat.emit(int(time / BEAT))


func on_beat() -> bool:
	if not running:
		return false
	var off := fposmod(time, BEAT)
	return minf(off, BEAT - off) <= GRACE


## One right on the beat, falling to zero before the next.
func pulse() -> float:
	return pow(1.0 - fposmod(time, BEAT) / BEAT, 2.0) if running else 0.0


## Seconds until the first beat that is at least this far away.
func next(after: float) -> float:
	if not running:
		return after
	return ceilf((time + after) / BEAT - 0.001) * BEAT - time
