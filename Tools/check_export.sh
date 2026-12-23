#!/usr/bin/env bash
# Packs the game as the iOS export does, runs the pack, and checks that every
# level, resource, and scene in it matches the project (Git Bash). It needs no
# export templates. Pass an existing pack to check that one instead.
#
# The normal tests cannot see export faults: Godot 4.7.2 silently emptied the
# packed arrays in our .tres files when it converted them to binary.
root="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT:-$(ls "$root"/Tools/godot/*_console.exe 2>/dev/null | head -1)}"
project="$root/GameProject"
mkdir -p "$root/Tests-output/export"
# Godot needs a Windows path here, and the pack must run outside the project.
cd "$root/Tests-output/export" || exit 1
out="$(pwd -W 2>/dev/null || pwd)"
dump="$(cd "$project/tests" && (pwd -W 2>/dev/null || pwd))/dump_resources.gd"
pack="${1:-$out/game.zip}"
failed=0
report() { if [ "$1" = 0 ]; then echo "PASS $2"; else echo "FAIL $2 (see $out/$3)"; failed=1; fi; }

# Old results must never count as a pass.
echo "not run" >project.txt
echo "not run either" >pack.txt
if [ -z "$1" ]; then
	timeout 60 "$godot" --headless --path "$project" --export-pack "iOS" "$pack" >export.log 2>&1
	code=$?
	report $code "export" export.log
	# Without this, the checks below would test an older pack.
	[ $code = 0 ] || exit 1
fi

timeout 40 "$godot" --headless --path "$project" --script "$dump" -- "$out/project.txt" >dump_project.log 2>&1 &
timeout 40 "$godot" --headless --main-pack "$pack" --script "$dump" -- "$out/pack.txt" >dump_pack.log 2>&1 &
run() {
	timeout 40 "$godot" --headless --main-pack "$pack" "${@:2}" --quit-after 300 >"$1.log" 2>&1
	code=$?
	# Quitting in the middle of a sound prints this line in the project too.
	[ $code = 0 ] && ! grep -E "SCRIPT ERROR|^ERROR" "$1.log" | grep -qv "resources still in use at exit"
	echo $? >"$1.exit"
}
run menu &
run ride res://scenes/main.tscn &
wait
report "$(cat menu.exit)" "packed level list runs" menu.log
report "$(cat ride.exit)" "packed level runs" ride.log
tail -1 project.txt | grep -q "^END" && diff --strip-trailing-cr project.txt pack.txt >difference.txt
report $? "$(wc -l <project.txt) values match the project" difference.txt
exit $failed
