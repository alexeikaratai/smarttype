# Starts a SmartType bundle and fails unless it is still running 5 s later. Run by CI, on the
# runner that built the bundle and on an older macOS.
#
# A framework or symbol missing on this macOS stops the app before its first line runs; still
# alive after 5 s, it got through launch into its run loop. Meant for a fresh runner: on a
# person's Mac it would put a second SmartType in the menu bar, and a build macOS no longer
# trusts would open Settings as the first launch after an update.
#
#   sh scripts/launch-check.sh path/to/SmartType.app

set -eu

app="${1:?usage: sh scripts/launch-check.sh path/to/SmartType.app}"
macos="$(sw_vers -productVersion)"
log="$(mktemp)"

"${app}/Contents/MacOS/SmartType" > "${log}" 2>&1 &
pid=$!
sleep 5

if ! kill -0 "${pid}" 2>/dev/null; then
  status=0
  wait "${pid}" || status=$?
  cat "${log}"
  echo "::error::SmartType exited with status ${status} within 5 s on macOS ${macos}"
  exit 1
fi

kill "${pid}"
echo "SmartType ran for 5 s on macOS ${macos}"
