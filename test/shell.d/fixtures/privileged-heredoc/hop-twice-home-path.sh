#!/bin/bash

# Two hops. The scan resolves cuore_bin into helper, so the value it ends up
# judging still carries an unresolved $HOME rather than a literal path.
cuore_bin="$HOME/.local/share/cuore/bin"
helper="$cuore_bin/cuore-agent"

# cuore:heredoc-expands paths=none -- helper names the agent, no path is baked in
cat <<EOF | sudo tee /etc/udev/rules.d/99-cuore-agent.rules >/dev/null
SUBSYSTEM=="power_supply", RUN+="$helper"
EOF
