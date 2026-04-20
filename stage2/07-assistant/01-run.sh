#!/bin/bash -e

repo=https://github.com/RooK-computer/keymaker.git

if [[ -d "${STAGE_WORK_DIR}/assistant" ]]; then
	rm -R "${STAGE_WORK_DIR}/assistant"
fi


git clone "$repo" "${STAGE_WORK_DIR}/assistant"

for script in ${STAGE_WORK_DIR}/assistant/scripts/*.sh; do
	install -m 755 "$script" "${ROOTFS_DIR}/usr/bin"
done

if ! grep rook-ui "${ROOTFS_DIR}/home/pi/.profile" >/dev/null ; then
	cat <<EOF >> "${ROOTFS_DIR}/home/pi/.profile"
rook-ui
EOF
fi

install files/overwatch.deb "${ROOTFS_DIR}"
install files/rook-agent.deb "${ROOTFS_DIR}"
install files/rook-console-ui.deb "${ROOTFS_DIR}"
install files/rook-openvpn-client.deb "${ROOTFS_DIR}"

on_chroot<<EOF
dpkg -i overwatch.deb
dpkg -i rook-agent.deb
dpkg -i rook-openvpn-client.deb
dpkg -i rook-console-ui.deb
rm overwatch.deb rook-agent.deb rook-openvpn-client.deb rook-console-ui.deb
EOF

install files/overwatch.conf "${ROOTFS_DIR}/etc/overwatch"
install -m 755 files/shutdown.sh "${ROOTFS_DIR}/etc/overwatch"
install -m 755 files/gateway_ssh_ed25519.pub "${ROOTFS_DIR}/home/pi/.ssh/authorized_keys"

on_chroot<<EOF
chown pi /home/pi/.ssh
chown pi /home/pi/.ssh/authorized_keys
EOF
