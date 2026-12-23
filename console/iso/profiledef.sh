#!/usr/bin/env bash
# Archiso profile metadata for Joynexa Console.
iso_name="joynexa-console"
iso_label="JOYNEXA_$(date +%Y%m)"
iso_publisher="Joynexa"
iso_application="Joynexa Console live environment"
iso_version="0.2.0"
install_dir="joynexa"
buildmodes=('iso')
bootmodes=('uefi-x64.systemd-boot.esp' 'uefi-x64.systemd-boot.eltorito' 'bios.syslinux')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
