# Upgrades must not delete the version a running process is executing from:
# mise up would prune the old install dir out from under a live session.
mise settings set upgrade.auto_prune false

cuore-mise-install claude
cuore-mise-install crush
cuore-mise-install gemini
cuore-mise-install gh
cuore-mise-install opencode
cuore-mise-install npm:playwright playwright
cuore-mise-install pi
cuore-mise-install github:can1357/oh-my-pi omp
# Cursor's own installer links the same path, so a re-provision keeps it.
cuore-cmd-missing cursor-agent && cuore-mise-install cursor-agent
cuore-mise-install npm:@kitlangton/ghui ghui
cuore-mise-install aqua:modem-dev/hunk hunk
# Every line above writes a stub and cannot fail. This one can: it exits
# non-zero when Hermes Desktop owns Hermes but has not finished setting it up,
# and this leaf is sourced under `bash -eE`, so that would abort the rest of
# cuore-provision-user -- the default browser, the mailto handler and the
# finalize-user marker all come after it.
cuore-install-hermes-cli || true
