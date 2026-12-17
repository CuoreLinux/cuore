# `>|` is a plain redirect with noclobber overridden, not a redirect into a pipe.
cat >|/etc/cuore/agent.conf <<EOF
helper=$HOME/.local/share/cuore/bin/cuore-agent
EOF
