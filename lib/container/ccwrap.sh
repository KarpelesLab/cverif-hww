#!/bin/sh
# Installed (as a symlink named after the tool, e.g. arm-none-eabi-gcc) in a directory put
# first on PATH during the instrumented rebuild. Records one invocation (working directory,
# real tool, arguments; NUL-separated) in $HWW_CCLOG, then runs the real tool with exactly
# the same arguments, so the build's outputs are unchanged.
self_dir=$(cd "$(dirname "$0")" && pwd -P)
name=$(basename "$0")
real=
old_ifs=$IFS
IFS=:
for d in $PATH; do
    [ -n "$d" ] || continue
    [ "$(cd "$d" 2>/dev/null && pwd -P)" = "$self_dir" ] && continue
    if [ -x "$d/$name" ]; then real=$d/$name; break; fi
done
IFS=$old_ifs
if [ -z "$real" ]; then
    echo "ccwrap: no real $name on PATH" >&2
    exit 127
fi
if [ -n "${HWW_CCLOG:-}" ]; then
    f=$(mktemp "$HWW_CCLOG/inv.XXXXXXXXXX")
    { printf '%s\0' "$PWD" "$real"; printf '%s\0' "$@"; } >"$f"
fi
exec "$real" "$@"
