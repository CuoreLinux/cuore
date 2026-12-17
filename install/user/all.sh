run_logged "$CUORE_INSTALL/user/theme.sh"
run_logged "$CUORE_INSTALL/user/sizes.sh"
run_logged "$CUORE_INSTALL/user/git.sh"
run_logged "$CUORE_INSTALL/user/xcompose.sh"

run_logged "$CUORE_INSTALL/user/hardware/asus/fix-audio-mixer.sh"
run_logged "$CUORE_INSTALL/user/hardware/asus/fix-mic.sh"
run_logged "$CUORE_INSTALL/user/hardware/framework/fix-f13-amd-audio-input.sh"
run_logged "$CUORE_INSTALL/user/hardware/dell/xps13-text-scaling.sh"
run_logged "$CUORE_INSTALL/user/hardware/fix-nouveau-cursor.sh"
run_logged "$CUORE_INSTALL/user/hardware/keyboard-light.sh"

run_logged "$CUORE_INSTALL/user/default-keyring.sh"
