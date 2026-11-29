#!/system/bin/sh
# Runs by KernelSU after a hot install moved this module into place. The
# installer waits at most 30 seconds and shows this output, so stay quick and
# start anything long-running in the background.
MODDIR=${0%/*}
STATE=/data/adb/kmgr
BIN="$MODDIR/bin/kmgr"
cd "$MODDIR" || exit 0

ver=$(sed -n 's/^version=//p' "$MODDIR/module.prop" 2>/dev/null)
if [ -n "$ver" ]; then
  echo "- kmgr ${ver#v} is live"
else
  echo "- kmgr updated"
fi

if [ ! -x "$BIN" ]; then
  echo "! $BIN is missing or not executable; reboot and reinstall"
  exit 0
fi
if ! "$BIN" version >/dev/null 2>&1; then
  echo "! $BIN does not run on this kernel; reboot and reinstall"
  exit 0
fi

# The old version is not stopped for us. The only long-running process this
# module starts is the opt-in thermal-hold watcher; kill instances that still
# run the previous binary and restart it from the new one.
for p in /proc/[0-9]*; do
  [ -r "$p/cmdline" ] || continue
  cmd=$(tr '\000' ' ' < "$p/cmdline" 2>/dev/null)
  case "$cmd" in
    *"/bin/kmgr hold-thermal"*) kill "${p#/proc/}" 2>/dev/null ;;
  esac
done

if [ -f "$STATE/hold_thermal" ]; then
  "$BIN" hold-thermal --interval 10000 </dev/null >/dev/null 2>&1 &
  echo "- Thermal hold watcher restarted"
fi
