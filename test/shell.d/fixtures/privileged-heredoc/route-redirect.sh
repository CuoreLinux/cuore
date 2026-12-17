# A plain redirect into /etc, no sudo: the command re-execs itself as root.
cat >/etc/cuore/agent.conf <<EOF
helper=$HOME/.local/share/cuore/bin/cuore-agent
EOF
