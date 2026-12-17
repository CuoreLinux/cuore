#!/bin/bash

cat <<EOF >/tmp/cuore-review-unit
[Service]
ExecStart=$HOME/.local/bin/payload
EOF
sudo install -m 644 /tmp/cuore-review-unit /etc/systemd/system/review.service
