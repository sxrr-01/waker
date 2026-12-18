#!/usr/bin/env bash
set -euo pipefail

instdir="$HOME/waker"

echo "Requires Wake-on-Lan to be set up on Target Device and 'wakeonlan' to be installed on Remote Machine."
read -r -p "Press Enter to continue..." < /dev/tty

read -r -p "Enter Remote Username: " user < /dev/tty
read -r -p "Enter Remote IP: " ip < /dev/tty
read -r -p "Enter MAC Address of Target Device: " mac < /dev/tty

if [[ -z "$user" || -z "$ip" || -z "$mac" ]]; then
    echo -e "\nInput required for every field"
    exit 1
fi

if [ -d "$instdir" ] && grep -qx "alias lanwake='$instdir/wakeup.sh'" "$HOME/.bashrc"; then
    echo -e "\nAlready Installed, deleting $instdir, cleaning up .bashrc and reinstalling in 10 seconds. Ctrl+C to abort."
    sleep 10
    rm -rf "$instdir"
    sed -i "\|^alias lanwake='${instdir}/wakeup\.sh'\$|d" "$HOME/.bashrc"
fi

mkdir -p "$instdir"
touch "$instdir"/wakeup.sh

cat << EOF >> "$instdir"/wakeup.sh
ssh $user@$ip "wakeonlan $mac"
EOF

chmod +x "$instdir"/wakeup.sh

echo "alias lanwake='$instdir/wakeup.sh'" >> "$HOME/.bashrc"

echo "Installed. Restart your Shell to make 'lanwake' available."
