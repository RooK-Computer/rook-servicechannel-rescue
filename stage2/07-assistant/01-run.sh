#!/bin/bash -e

repo=https://github.com/RooK-computer/keymaker.git

if [[ -d "${STAGE_WORK_DIR}/assistant" ]]; then
	rm -R "${STAGE_WORK_DIR}/assistant"
fi


git clone "$repo" "${STAGE_WORK_DIR}/assistant"

for script in ${STAGE_WORK_DIR}/assistant/scripts/*.sh; do
	install -m 755 "$script" "${ROOTFS_DIR}/usr/bin"
done

if ! grep keymaker "${ROOTFS_DIR}/home/pi/.profile" >/dev/null ; then
	cat <<EOF >> "${ROOTFS_DIR}/home/pi/.profile"
keymaker
EOF
fi

install files/overwatch.deb "${ROOTFS_DIR}"
on_chroot<<EOF
dpkg -i overwatch.deb
rm overwatch.deb
EOF

install files/overwatch.conf "${ROOTFS_DIR}/etc/overwatch"
install -m 755 files/shutdown.sh "${ROOTFS_DIR}/etc/overwatch"

