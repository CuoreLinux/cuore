-- Volume, brightness, keyboard backlight, and touchpad controls.
o.bind("XF86AudioRaiseVolume", "Volume up", "cuore-audio-output-volume raise", { locked = true, repeating = true })
o.bind("XF86AudioLowerVolume", "Volume down", "cuore-audio-output-volume lower", { locked = true, repeating = true })
o.bind("XF86AudioMute", "Mute", "cuore-audio-output-volume mute-toggle", { locked = true })
o.bind("XF86AudioMicMute", "Mute microphone", "cuore-audio-input-mute", { locked = true })
o.bind("XF86MonBrightnessUp", "Brightness up", "cuore-brightness-display +5%", { locked = true, repeating = true })
o.bind("XF86MonBrightnessDown", "Brightness down", "cuore-brightness-display 5%-", { locked = true, repeating = true })
o.bind("SHIFT + XF86MonBrightnessUp", "Brightness maximum", "cuore-brightness-display 100%", { locked = true, repeating = true })
o.bind("SHIFT + XF86MonBrightnessDown", "Brightness minimum", "cuore-brightness-display 1%", { locked = true, repeating = true })
o.bind("XF86KbdBrightnessUp", "Keyboard brightness up", "cuore-brightness-keyboard up", { locked = true, repeating = true })
o.bind("XF86KbdBrightnessDown", "Keyboard brightness down", "cuore-brightness-keyboard down", { locked = true, repeating = true })
o.bind("XF86KbdLightOnOff", "Keyboard backlight cycle", "cuore-brightness-keyboard cycle", { locked = true })
o.bind_toggle("XF86TouchpadToggle", "Toggle touchpad", "touchpad", { locked = true })
o.bind("XF86TouchpadOn", "Enable touchpad", "cuore-toggle-touchpad on", { locked = true })
o.bind("XF86TouchpadOff", "Disable touchpad", "cuore-toggle-touchpad off", { locked = true })

-- Precise volume and brightness controls.
o.bind("ALT + XF86AudioRaiseVolume", "Volume up precise", "cuore-audio-output-volume +1", { locked = true, repeating = true })
o.bind("ALT + XF86AudioLowerVolume", "Volume down precise", "cuore-audio-output-volume -1", { locked = true, repeating = true })
o.bind("ALT + XF86MonBrightnessUp", "Brightness up precise", "cuore-brightness-display +1%", { locked = true, repeating = true })
o.bind("ALT + XF86MonBrightnessDown", "Brightness down precise", "cuore-brightness-display 1%-", { locked = true, repeating = true })

-- Media controls.
o.bind("XF86AudioNext", "Next track", "cuore-shell media next", { locked = true })
o.bind("ALT + XF86AudioPlay", "Next track", "cuore-shell media next", { locked = true })
o.bind("XF86AudioPause", "Pause", "cuore-shell media playPause", { locked = true })
o.bind("XF86AudioPlay", "Play", "cuore-shell media playPause", { locked = true })
o.bind("XF86AudioPrev", "Previous track", "cuore-shell media previous", { locked = true })
o.bind("ALT + SHIFT + XF86AudioPlay", "Previous track", "cuore-shell media previous", { locked = true })
o.bind("XF86Eject", "Eject media", "eject", { locked = true })

o.bind("SHIFT + XF86AudioMute", "Switch audio output", "cuore-audio-output-switch", { locked = true })
o.bind("SHIFT + XF86AudioPause", "Switch media source", "cuore-audio-source-switch", { locked = true })
o.bind("SHIFT + XF86AudioPlay", "Switch media source", "cuore-audio-source-switch", { locked = true })

-- Function-row keys that laptops such as recent ThinkPads print beside the
-- sound and brightness ones. Bound by the name the key sends, so
-- each works wherever the key exists. XF86Favorites (the star) is left free
-- for the user's own choice.
o.bind("XF86Display", "Display", "cuore-shell shell toggle cuore.monitor")
o.bind("XF86NotificationCenter", "Show or hide waiting notifications", "cuore-shell notifications toggleHistory")
o.bind("SHIFT + XF86NotificationCenter", "Clear all notifications", "cuore-shell notifications clear")
-- The kernel switches the radios itself; these only say what happened.
o.bind("XF86WLAN", "Airplane mode message", "cuore-airplane-notice", { locked = true })
o.bind("XF86RFKill", "Airplane mode message", "cuore-airplane-notice", { locked = true })

