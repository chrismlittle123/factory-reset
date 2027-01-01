#!/bin/bash

# Connect this Air to the M4 MacBook Pro, both ways: run after ./setup-github.sh,
# in an iTerm2 tab, with both Macs awake and on the same Wi-Fi.
#
#   1. the Air's key for the M4, the M4's pinned identity, and ~/.ssh/config
#   2. the M4 lets the Air in        (asks for the M4's password, once)
#   3. the Air lets the M4 in        (asks for the Air's password, for sudo)
#   4. the M4 learns the Air's new address and identity
#   5. both directions are checked, and the Air's Amplify profile is saved
#
# Then:  ssh m4-work              a session on the M4 that stays open
#        ssh m4 'command'         run one thing on the M4
#
# Each reset gives the Air a new key and identity, so step 2 swaps the Air's old
# key on the M4 for the new one, and step 4 replaces what the M4 knows about it.
# Everything kept here is public: the M4's name, its identity and its key.
#
# If the M4 was reset too, its identity and key change: step 1 stops at "Host key
# verification failed". Don't work around it. Set the M4 up again with Amplify's
# connect/m4.sh, then update M4_IDENTITY and M4_KEY below.
#
# Safe to run again. To close the Air to the M4:  ./setup-m4.sh off

set -euo pipefail

M4_HOST="Clients-MacBook-Pro.local"
M4_USER="client"
M4_IDENTITY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILJLrzNhYrd5DcHK6U2KTVaoTK8Gp54QKJVx8NrX3Jo0"
M4_KEY="restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBmkDYMKJbs+FKhImgDs3F5vdGih8PkXPQdbTtOhBYni amplify-m4"
PURPOSE="its the main UI for what i do, everything is on this Mac as the UI, but need the M4 power as the backend, think of the two in this way. achieving the same work but working in tandem, as if this air is my screen and the m4 is a mac ultra or something"

ME="$(id -un)"
KEY="$HOME/.ssh/amplify_m4"
CONFIG="$HOME/.ssh/config"
AUTHORIZED="$HOME/.ssh/authorized_keys"
AMPLIFY="$HOME/GitHub/personal/amplify"

if [ "${1:-}" = off ]; then
    sudo launchctl bootout system/com.openssh.sshd 2>/dev/null || true
    sudo launchctl disable system/com.openssh.sshd
    if [ -f "$AUTHORIZED" ]; then
        grep -v ' amplify-m4$' "$AUTHORIZED" > "$AUTHORIZED.new" || true
        mv "$AUTHORIZED.new" "$AUTHORIZED"; chmod 600 "$AUTHORIZED"
    fi
    echo "Off: Remote Login is off and the M4's key is gone. The Air can still reach the M4."
    exit 0
fi

echo "[1/5] the Air's key and ~/.ssh/config..."
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"; touch "$CONFIG"; chmod 600 "$CONFIG"
[ -f "$KEY" ] || ssh-keygen -q -t ed25519 -N "" -C amplify-air -f "$KEY"
echo "m4 $M4_IDENTITY" > "$HOME/.ssh/amplify_known_hosts"   # Only the real M4 is accepted.
if ! grep -q "^# Amplify: the M4" "$CONFIG"; then
    cp "$CONFIG" "$CONFIG.before-amplify"
    { cat <<END
# Amplify: the M4
Host m4 m4-work
  HostName $M4_HOST
  User $M4_USER
  IdentityFile $KEY
  IdentitiesOnly yes
  HostKeyAlias m4
  UserKnownHostsFile $HOME/.ssh/amplify_known_hosts
  StrictHostKeyChecking yes
  ServerAliveInterval 30
Host m4-work
  RequestTTY yes
  RemoteCommand /opt/homebrew/bin/tmux new -A -s main
# End of Amplify

END
      cat "$CONFIG.before-amplify"; } > "$CONFIG"
fi
echo "  ✓ key at $KEY, and m4 / m4-work in ~/.ssh/config"

echo "[2/5] the M4 lets the Air in..."
if ssh -o BatchMode=yes -o ConnectTimeout=8 m4 true 2>/dev/null; then
    echo "  ✓ the M4 already lets this key in"
else
    echo "  → type the M4's password (for $M4_USER)"
    # Drops the Air's keys from before the reset, then adds this one.
    ssh -o PubkeyAuthentication=no -o ConnectTimeout=8 m4 \
        'umask 077; mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys; read -r k
         { grep -v " amplify-air$" ~/.ssh/authorized_keys || true; echo "$k"; } > ~/.ssh/authorized_keys.new
         mv ~/.ssh/authorized_keys.new ~/.ssh/authorized_keys' < "$KEY.pub"
    ssh -o BatchMode=yes -o ConnectTimeout=8 m4 true || { echo "✗ the M4 still refuses this key"; exit 1; }
    echo "  ✓ the M4 lets this key in"
fi

echo "[3/5] the Air lets the M4 in (Remote Login for $ME only)..."
echo "  → type this Air's password if sudo asks"
sudo -v
GROUP=com.apple.access_ssh
dscl . -read /Groups/$GROUP >/dev/null 2>&1 || sudo dseditgroup -o create -q $GROUP
for part in NestedGroups GroupMembers GroupMembership; do sudo dscl . -delete /Groups/$GROUP $part 2>/dev/null || true; done
sudo dseditgroup -o edit -a "$ME" -t user $GROUP
[ "$(dscl . -read /Groups/$GROUP GroupMembership)" = "GroupMembership: $ME" ] ||
    { echo "✗ couldn't limit Remote Login to $ME, so nothing was opened"; exit 1; }
touch "$AUTHORIZED"; chmod 600 "$AUTHORIZED"
grep -qxF "$M4_KEY" "$AUTHORIZED" || echo "$M4_KEY" >> "$AUTHORIZED"
sudo ssh-keygen -A >/dev/null
sudo launchctl enable system/com.openssh.sshd
sudo launchctl bootstrap system /System/Library/LaunchDaemons/ssh.plist 2>/dev/null || true
for _ in 1 2 3 4 5; do nc -z -w1 127.0.0.1 22 2>/dev/null && break; sleep 1; done
nc -z -w1 127.0.0.1 22 2>/dev/null ||
    { echo "✗ Remote Login didn't start: turn it on in System Settings > General > Sharing, then run this again"; exit 1; }
echo "  ✓ Remote Login is on for $ME, and the M4's key is in"

echo "[4/5] the M4 learns the Air's address and identity..."
ADDRESS="$(scutil --get LocalHostName).local"
IDENTITY="$(cut -d' ' -f1,2 /etc/ssh/ssh_host_ed25519_key.pub)"
printf '%s %s %s\n' "$ADDRESS" "$ME" "$IDENTITY" | ssh -o BatchMode=yes m4 '
    umask 077; read -r address user type key
    mkdir -p ~/Library/Application\ Support/Amplify
    echo "$address $user $type $key" > ~/Library/Application\ Support/Amplify/air-address
    touch ~/.ssh/amplify_known_hosts
    { grep -v "^air " ~/.ssh/amplify_known_hosts || true; echo "air $type $key"; } > ~/.ssh/amplify_known_hosts.new
    mv ~/.ssh/amplify_known_hosts.new ~/.ssh/amplify_known_hosts
    touch ~/.ssh/config
    if ! grep -q "^# Amplify: the Air" ~/.ssh/config; then
        printf "%s\n" "# Amplify: the Air" "Host air" "  HostName $address" "  User $user" \
            "  IdentityFile ~/.ssh/amplify_air" "  IdentitiesOnly yes" "  HostKeyAlias air" \
            "  UserKnownHostsFile ~/.ssh/amplify_known_hosts" "  StrictHostKeyChecking yes" \
            "# End of Amplify" "" | cat - ~/.ssh/config > ~/.ssh/config.new
        mv ~/.ssh/config.new ~/.ssh/config
    fi'
echo "  ✓ the M4 knows this Air as $ADDRESS"

echo "[5/5] checking both ways, and saving the Air's profile..."
ssh -o BatchMode=yes m4 true && echo "  ✓ Air → M4"
ssh -o BatchMode=yes m4 'ssh -o BatchMode=yes -o ConnectTimeout=8 air true' ||
    { echo "✗ the M4 can't reach this Air. Its key (~/.ssh/amplify_air on the M4) must be the one in M4_KEY"; exit 1; }
echo "  ✓ M4 → Air"
if [ -f "$AMPLIFY/machine.py" ]; then
    python3 "$AMPLIFY/machine.py" --purpose "$PURPOSE" >/dev/null && echo "  ✓ the Air's Amplify profile is saved"
else
    echo "  - Amplify isn't cloned yet: later, run  python3 machine.py --purpose \"...\"  in it"
fi

echo ""
echo "Connected both ways. To work on the M4:  ssh m4-work"
echo "Optional: for the M4 to read Downloads, turn on System Settings > General > Sharing >"
echo "Remote Login (i) > \"Allow full disk access for remote users\". It also opens Mail and Messages."
