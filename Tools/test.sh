#!/usr/bin/env bash
# Runs the compile check, then every physics test in parallel (Git Bash).
# GODOT selects another engine binary; FPS sets the simulated render rate; JOBS
# sets how many tests run at once. Use 2 when memory is short, or tests crash.
# TESTS picks tests by name.
root="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT:-$(ls "$root"/Tools/godot/*_console.exe 2>/dev/null | head -1)}"
project="$root/GameProject"
export FPS="${FPS:-60}"
out="$root/Tests-output/fps$FPS"
jobs="${JOBS:-6}"
mkdir -p "$out"

if [ -z "$SKIP_IMPORT" ]; then
	# A half-finished import makes every later result meaningless.
	if ! timeout 60 "$godot" --headless --path "$project" --import >"$out/import.log" 2>&1; then
		echo "FAIL import (see $out/import.log). Run it again before trusting any test."
		exit 1
	fi
fi
# The compile check does not depend on the tests, so it runs beside them.
timeout 60 "$godot" --headless --path "$project" \
	--script "$root/.claude/skills/godot-gdscript/assets/check_scripts_compile.gd" \
	>"$out/compile.log" 2>&1 &
compile_pid=$!

# Names come from the runner, so a new test is picked up automatically.
tests=$(sed -n 's/^func _test_\([a-z_]*\)().*/\1/p' "$project/tests/test_runner.gd")
tests="${TESTS:-$tests}"
# Old results must never count as a pass.
for t in $tests; do echo "not run" >"$out/$t.exit"; done
run_one() {
	timeout 120 "$1" --headless --fixed-fps "$FPS" --path "$2" \
		--script res://tests/test_runner.gd -- "$4" >"$3/$4.log" 2>&1
	echo $? >"$3/$4.exit"
}
export -f run_one
printf "%s\n" $tests | xargs -P "$jobs" -I{} bash -c 'run_one "$@"' _ "$godot" "$project" "$out" {}

failed=0
if wait $compile_pid; then echo "PASS compile check"; else echo "FAIL compile check"; cat "$out/compile.log"; failed=1; fi
for t in $tests; do
	if [ "$(cat "$out/$t.exit")" = 0 ] && ! grep -qE 'SCRIPT ERROR|^ERROR:' "$out/$t.log"; then
		echo "PASS $t"
	else
		echo "FAIL $t (exit $(cat "$out/$t.exit"))"; failed=1
	fi
	grep -E '^(ok|FAIL|INFO)|ERROR' "$out/$t.log" | sed 's/^/     /'
done
exit $failed
