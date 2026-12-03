# Joynexa bootable ISO builder

This builder creates a bootable BIOS + UEFI ISO from a Windows ISO supplied by
the operator. It preserves the source Windows installation files unchanged
and adds one edition-specific Joynexa setup ZIP under `Joynexa/`.

It does **not** create a modified Windows edition, inject drivers into Windows,
download or redistribute Windows media, activate Windows, bypass requirements,
or disable security features. Joynexa runs as an optional post-install setup.

## Requirements

- Linux (including Lubuntu) with Python 3.10+ and `xorriso`.
- An official Windows ISO obtained directly from Microsoft and used in
  accordance with its license.
- The exact SHA-256 published by Microsoft for that ISO.
- Enough free disk space for the extracted media tree and output ISO (roughly
  twice the source ISO size, sometimes more).

Install xorriso on Debian/Ubuntu:

```bash
sudo apt update
sudo apt install xorriso
```

## Build one edition

From the Joynexa repository root:

```bash
python3 tools/windows/joynexa-iso-builder.py --self-test
python3 tools/windows/joynexa-iso-builder.py \
  --source-iso "$HOME/Downloads/Windows.iso" \
  --edition modern \
  --expected-sha256 YOUR_OFFICIAL_64_CHARACTER_SHA256 \
  --output "$HOME/Downloads/Joynexa-Modern.iso"
```

Supported editions: `core`, `play`, `productivity`, `modern`, `retro`, `legacy`.

The builder verifies the source hash, extracts the original media using xorriso,
checks for the standard BIOS and UEFI boot images, generates the matching
edition setup kit, and creates an ISO with BIOS/UEFI El Torito entries, UDF,
and hybrid GPT metadata. It refuses to overwrite an existing output file.

A JSON report is written beside the ISO (`Joynexa-Modern.iso.json`) with
source and output hashes and explicit safety assertions.

## Important limits

- The Windows payload is copied byte-for-byte at the file level; the Windows
  WIM/ESD is not customized.
- Joynexa setup is not part of Windows Setup and is not automatically executed.
  After Windows installation, open `Joynexa/`, extract the setup ZIP,
  read its README, and launch it manually.
- This build process does not prove the ISO boots on every machine. Test in a
  virtual machine and on supported hardware before release.
- Do not upload a user-provided Windows ISO or its extracted contents to GitHub
  Actions, releases, or public artifact storage. Keep the ISO local.
