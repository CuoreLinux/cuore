# Set default XCompose that is triggered with CapsLock
tee ~/.XCompose >/dev/null <<EOF
# Run cuore-restart-xcompose to apply changes

# Include fast emoji access
include "/usr/share/cuore/default/xcompose"

# Identification
<Multi_key> <space> <n> : "$CUORE_USER_NAME"
<Multi_key> <space> <e> : "$CUORE_USER_EMAIL"
EOF
