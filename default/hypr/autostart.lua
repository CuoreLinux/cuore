hl.on("hyprland.start", function()
  -- Slow app launch fix -- set systemd vars before starting session services.
  -- One command, in this order: commands started on their own run side by
  -- side, and the two imports carry the session's old SHELL. The account's
  -- login shell is set last, so a changed shell needs no restart.
  hl.exec_cmd("systemctl --user import-environment $(env | cut -d'=' -f 1); dbus-update-activation-environment --systemd --all; cuore-session-shell-sync")

  hl.exec_cmd("cuore-launch-shell")
  hl.exec_cmd("cuore-provision-first-run")
  hl.exec_cmd("cuore-powerprofiles-init")
  hl.exec_cmd(o.launch("cuore-hyprland-monitor-watch"))
  hl.exec_cmd(o.launch("udiskie --automount --no-notify --no-tray"))
  -- After booting a snapshot from the boot menu, a notice offers to restore it
  -- (D151); on a normal boot this exits at once.
  hl.exec_cmd(o.launch("cuore-snapshot-notice"))

  -- Run post-boot hooks after startup config has loaded.
  hl.exec_cmd("sleep 2 && cuore-hook post-boot")
end)
