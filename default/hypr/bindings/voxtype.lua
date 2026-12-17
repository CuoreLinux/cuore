if o.cmd_present("voxtype") then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "voxtype record toggle")
  o.bind("F9", "Start dictation (push-to-talk)", "voxtype record start")
  o.bind("F9", "Stop dictation (push-to-talk)", "voxtype record stop", { release = true })
  -- The call keys of a laptop's function row have no phone to answer.
  o.bind("XF86PickupPhone", "Start dictation", "voxtype record start")
  o.bind("XF86HangupPhone", "Stop dictation", "voxtype record stop")
end
