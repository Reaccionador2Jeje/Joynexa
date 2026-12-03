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
edition setup kit, and creates an ISO with BIOS/UEFI El Torito entries, ISO9660 level 3, Joliet, and hybrid GPT metadata. It refuses to overwrite an existing output file.

A JSON report is written beside the ISO (`Joynexa-Modern.iso.json`) with
source and output hashes and explicit safety assertions.

## Important limits

- The Windows installation files are copied without servicing the Windows WIM/ESD. The new ISO filesystem uses ISO9660 level 3 and Joliet; it does not add a UDF filesystem. Compatibility with Windows Setup must be confirmed by VM boot tests before release.
- Joynexa setup is not part of Windows Setup and is not automatically executed.
  After Windows installation, open `Joynexa/`, extract the setup ZIP,
  read its README, and launch it manually.
- This build process does not prove the ISO boots on every machine. Test in a
  virtual machine and on supported hardware before release.
- Never publish a plaintext user-provided Windows ISO or its extracted contents.
  The GitHub Actions workflow below stores only a passphrase-encrypted artifact.


## Build on GitHub Actions (recommended)

The manual workflow is `.github/workflows/joynexa-iso-builder.yml`. It runs on a GitHub-hosted Linux runner, so your personal PC does not perform ISO extraction or mastering.

Because the Joynexa repository is public, the workflow never uploads a plaintext Windows ISO. Before using it:

1. Open GitHub **Settings → Secrets and variables → Actions** for this repository.
2. Add the repository secret `JOYNEXA_ISO_ARTIFACT_PASSWORD` with a randomly generated password of at least 24 characters. Keep it private.
3. Add `JOYNEXA_ISO_SOURCE_URL` as another repository secret containing the direct HTTPS download URL from Microsoft. Keeping it secret avoids exposing temporary signed URLs in this public repository's workflow inputs.
4. Open **Actions → Joynexa ISO Builder → Run workflow**.
5. Choose the edition and enter the official 64-character SHA-256 for the exact ISO at the secret URL.
6. Download the encrypted artifact within 24 hours and extract its ZIP; inside is `Joynexa-<edition>.iso.gpg`.

The artifact is OpenPGP-encrypted with AES-256 and a strong passphrase-derived key before GitHub stores it. Only encrypted bytes are uploaded; the source and plaintext ISO are removed from the runner. Do not share the password or encrypted artifact publicly. GitHub Actions logs must not be used to publish Microsoft media.

Decrypt on a trusted computer with GnuPG (replace the filename):

```bash
gpg --output Joynexa-Modern.iso --decrypt Joynexa-modern.iso.gpg
```

Enter the repository secret you configured when GnuPG prompts for the passphrase. This workflow has not been run with a real Windows ISO yet. Actual ISO generation and boot testing remain pending until a valid official URL and matching checksum are supplied at dispatch time.
