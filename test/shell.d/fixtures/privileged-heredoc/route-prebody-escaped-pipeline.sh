#!/bin/bash

cat <<EOF | \
  sudo tee /etc/cuore/review.conf
ExecStart=$HOME/.local/bin/payload
EOF
