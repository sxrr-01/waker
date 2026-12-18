#!/usr/bin/env bash
set -euo pipefail

instdir="$HOME/waker"

if [[ "$instdir" == "$HOME" ]]; then
  exit 1
fi

echo "Requires Wake-on-Lan to be set up on Target Device and 'wakeonlan' to be installed on Remote Machine."
read -r -p "Press Enter to continue..."

echo -e "\nEnter Remote Username"
read -r user
echo -e "\nEnter Remote IP"
read -r ip
echo -e "\nEnter MAC Address of Target Device"
read -r mac

if [[ -z "$user" || -z "$ip" || -z "$mac" ]]; then
    echo -e "\nInput required for every field"
    exit 1
fi

if [ -d "$instdir" ] && grep -qx "alias lanwake='$instdir/wakeup.sh'" "$HOME/.bashrc"; then
    echo -e "\nAlready Installed, deleting $instdir, cleaning up .bashrc and reinstalling in 10 seconds. Ctrl+C to abort."
    sleep 10
    rm -rf "$instdir"
    sed -i '/lanwake/d' ~/.bashrc
fi

mkdir "$instdir"
touch "$instdir"/wakeup.sh

cat << EOF >> "$instdir"/wakeup.sh
ssh $user@$ip "wakeonlan $mac"
EOF

chmod +x $instdir/wakeup.sh

echo "alias lanwake='"$instdir"/wakeup.sh'" >> ~/.bashrc
