sudo dd status=none of=/etc/cuore/boot.conf <<EOF
cmdline=$boot_params
EOF
