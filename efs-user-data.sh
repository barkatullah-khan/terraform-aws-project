
#!/bin/bash
set -euxo pipefail


dnf install -y amazon-efs-utils


mkdir -p /mnt/shared


if ! grep -q "${file_system_id}:/ /mnt/shared efs" /etc/fstab; then
    echo "${file_system_id}:/ /mnt/shared efs _netdev,tls 0 0" >> /etc/fstab
fi


for attempt in {1..12}; do
    if mountpoint -q /mnt/shared; then
        break
    fi

    if mount -t efs -o tls "${file_system_id}:/" /mnt/shared; then
        break
    fi

    echo "EFS mount attempt $${attempt} failed. Retrying in 10 seconds..."
    sleep 10
done


if ! mountpoint -q /mnt/shared; then
    echo "ERROR: EFS could not be mounted."
    exit 1
fi


echo "$(hostname) joined the shared EFS filesystem" > "/mnt/shared/$(hostname).txt"

echo "EFS mounted successfully."
