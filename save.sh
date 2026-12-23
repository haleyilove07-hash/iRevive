#!/bin/bash

rm -rf ~/.ssh/known_hosts

cd "$(dirname "$0")" || exit
source ./device/dialog.sh

run_ssh_command() {
  ./device/sshpass -p 'alpine' ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@localhost -p2222 "$@"
}

copy_failed=0

copy_files() {
  ./device/sshpass -p 'alpine' scp -rP 2222 -o StrictHostKeyChecking=no root@localhost:"$1" ./files/ \
    || { show_dialog error "Failed to copy $2"; copy_failed=1; }
}

mkdir -p ./files

./device/iproxy 2222:22 > /dev/null 2>&1 &

echo "Mounting"
run_ssh_command 'mount_filesystems' || show_dialog error "Failed to mount filesystems"
echo "Mounted!"

copy_files "/mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist" "activation_record.plist"
copy_files "/mnt2/containers/Data/System/*/Library/internal/data_ark.plist" "data_ark.plist"
copy_files "/mnt2/mobile/Library/FairPlay/" "FairPlay folder"
copy_files "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist/" "com.apple.commcenter.device_specific_nobackup.plist"

run_ssh_command '/sbin/reboot' || show_dialog error "Failed to reboot"

if [ "$copy_failed" -eq 0 ]; then
  show_dialog info "Activation files saved!"
fi

kill %1 > /dev/null 2>&1

