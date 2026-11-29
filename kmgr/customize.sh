#!/system/bin/sh
# Install checks only. No system writes happen here.
SKIPUNZIP=0

ui_print "- Migu Kernel Manager (kmgr)"
ui_print "- Target: arm64 Android (Linux 4.19)"

if [ -f "$MODPATH/bin/kmgr" ]; then
  set_perm "$MODPATH/bin/kmgr" 0 0 0755
fi
# KernelSU sets the webroot permissions and SELinux context itself on install.

# --- Hot install -------------------------------------------------------------
# Current KernelSU (and managers that follow it) export KSU_HAS_HOT_INSTALL
# when they understand MODULE_HOT_INSTALL_REQUEST. Ask for a hot install so the
# new binary and WebUI are swapped into /data/adb/modules/kmgr as soon as this
# script returns, with no reboot and no 'update' flag left behind. KernelSU then
# runs hotinstall.sh from the new module with a 30s budget and shows its output.
#
# This module owns no system/ files, so nothing needs to wait for a mount
# (the guard keeps it that way if system/ is ever added). system.prop, initrc/
# and the boot scripts still apply on the next boot, as with any hot install.
#
# Older managers ignore the request and stage the install in modules_update:
# the module (and its WebUI) is only live after a reboot.
if [ "$KSU_HAS_HOT_INSTALL" = true ] && [ ! -d "$MODPATH/system" ]; then
  export MODULE_HOT_INSTALL_REQUEST=true
  if [ -f "$MODPATH/hotinstall.sh" ]; then
    export MODULE_HOT_RUN_SCRIPT=hotinstall.sh
  fi
  ui_print "- Hot install requested: the module applies when installation finishes"
else
  ui_print "- Reboot to apply the module"
fi

ui_print "- Done."
