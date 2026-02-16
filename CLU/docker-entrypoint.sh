#!/bin/bash
set -e

# Ensure HOME and username are available
USER_NAME=${OPENCLAW_USERNAME:-openclaw}
USER_HOME=$(getent passwd "$USER_NAME" | cut -d: -f6)

# Ensure .ssh exists with correct perms
if [ ! -d "$USER_HOME/.ssh" ]; then
  mkdir -p "$USER_HOME/.ssh"
  chmod 700 "$USER_HOME/.ssh"
  chown $USER_NAME:$USER_NAME "$USER_HOME/.ssh"
fi

# If authorized_keys missing (e.g., volume over home), restore template
if [ ! -f "$USER_HOME/.ssh/authorized_keys" ] && [ -f /etc/ssh-keys/authorized_keys_template ]; then
  cp /etc/ssh-keys/authorized_keys_template "$USER_HOME/.ssh/authorized_keys"
  chown $USER_NAME:$USER_NAME "$USER_HOME/.ssh/authorized_keys"
  chmod 600 "$USER_HOME/.ssh/authorized_keys"
fi

# Start sshd in foreground
exec /usr/sbin/sshd -D -e -o LogLevel=VERBOSE
