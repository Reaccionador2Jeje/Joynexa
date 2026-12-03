#!/usr/bin/env python3
"""Build a bootable Joynexa-branded wrapper ISO around operator-supplied Windows media.

The original Windows installation files are copied unchanged. Joynexa setup files
are added as optional post-install tools; no Windows payload is downloaded,
modified, activated, or redistributed by this tool.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parents[2]
SETUP_ENGINE = ROOT / "tools/windows/joynexa-setup-engine.py"
EDITIONS = ("core", "play", "productivity", "modern", "retro", "legacy")
BIOS_BOOT = "boot/etfsboot.com"
UEFI_BOOT = "efi/microsoft/boot/efisys.bin"


class BuildError(RuntimeError):
    pass


def sha256(path: pathlib.Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest().upper()


def run(command: list[str], *, cwd: pathlib.Path | None = None) -> str:
    result = subprocess.run(command, cwd=cwd, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, check=False)
    if result.returncode:
        raise BuildError(f"Command failed ({result.returncode}): {' '.join(command)}\n{result.stdout}")
    return result.stdout


def make_command(xorriso: str, tree: pathlib.Path, output: pathlib.Path, volume: str) -> list[str]:
    return [
        xorriso, "-as", "mkisofs",
        "-iso-level", "3", "-full-iso9660-filenames", "-joliet", "-joliet-long",
        "-volid", volume,
        "-eltorito-boot", BIOS_BOOT, "-no-emul-boot", "-boot-load-size", "8",
        "-eltorito-catalog", "boot/boot.cat",
        "-eltorito-alt-boot", "-e", UEFI_BOOT, "-no-emul-boot",
        "-isohybrid-gpt-basdat", "-o", str(output), str(tree),
    ]


def build(source: pathlib.Path, edition: str, expected_hash: str,
          output: pathlib.Path, xorriso: str) -> dict:
    source = source.resolve(strict=True)
    output = output.resolve()
    if not source.is_file() or source.suffix.lower() != ".iso":
        raise BuildError("Source must be an existing .iso file.")
    if source == output or output.exists():
        raise BuildError("Output must be a new path; existing files are never overwritten.")
    if not SETUP_ENGINE.is_file():
        raise BuildError(f"Setup engine is missing: {SETUP_ENGINE}")
    if shutil.which(xorriso) is None and not pathlib.Path(xorriso).is_file():
        raise BuildError("xorriso was not found. Install it with your Linux package manager.")
    actual_hash = sha256(source)
    if actual_hash != expected_hash.upper():
        raise BuildError(f"SHA-256 mismatch: expected {expected_hash.upper()}, got {actual_hash}.")
    output.parent.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="joynexa-iso-") as temp_name:
        work = pathlib.Path(temp_name)
        tree = work / "media"
        tree.mkdir()
        kit = work / f"joynexa-{edition}-setup.zip"
        run([sys.executable, str(SETUP_ENGINE), "--check"])
        run([sys.executable, str(SETUP_ENGINE), "--self-test"])
        run([sys.executable, str(SETUP_ENGINE), "--edition", edition, "--output", str(kit)])
        # Extract the supplied ISO without mounting or changing the source file.
        run([xorriso, "-osirrox", "on", "-indev", str(source), "-extract", "/", str(tree)])
        for required in (BIOS_BOOT, UEFI_BOOT):
            if not (tree / required).is_file():
                raise BuildError(f"Source ISO lacks required boot image: {required}")
        joynexa = tree / "Joynexa"
        joynexa.mkdir(exist_ok=False)
        shutil.copy2(kit, joynexa / kit.name)
        (joynexa / "START-HERE.txt").write_text(
            "Joynexa optional setup kit\n\n"
            "1. Install Windows using the original Windows Setup experience.\n"
            "2. Complete all licensing, account, privacy, and hardware prompts yourself.\n"
            "3. After Windows starts, open this folder and extract the edition setup ZIP.\n"
            "4. Read README.txt and launch the Joynexa installer manually.\n\n"
            "This ISO preserves the supplied Windows installation files unchanged.\n"
            "Joynexa is optional post-install personalization; it is not integrated into Windows Setup.\n",
            encoding="utf-8",
        )
        report = {
            "schema_version": 1,
            "product": "Joynexa Windows ISO",
            "edition": edition,
            "source_iso_name": source.name,
            "source_sha256": actual_hash,
            "source_windows_payload_modified": False,
            "source_windows_payload_downloaded": False,
            "windows_activation_modified": False,
            "hardware_requirements_bypassed": False,
            "security_controls_disabled": False,
            "joynexa_setup_kit": f"Joynexa/{kit.name}",
            "boot_modes": ["BIOS", "UEFI"],
            "filesystem_profiles": ["ISO9660 level 3", "Joliet"],
            "udf_included": False,
            "iso_created": True,
            "created_at_utc": datetime.now(timezone.utc).isoformat(),
        }
        (joynexa / "joynexa-iso-manifest.json").write_text(
            json.dumps(report, indent=2) + "\n", encoding="utf-8"
        )
        command = make_command(xorriso, tree, output, f"JOYNEXA_{edition.upper()}")
        run(command)
    if not output.is_file() or output.stat().st_size == 0:
        raise BuildError("xorriso did not produce a non-empty ISO.")
    boot_report = run([xorriso, "-indev", str(output), "-report_el_torito", "plain"])
    if "BIOS" not in boot_report.upper() or "UEFI" not in boot_report.upper():
        raise BuildError("The generated ISO did not report both BIOS and UEFI boot entries.")
    report["boot_entries_verified"] = ["BIOS", "UEFI"]
    report["output_iso_name"] = output.name
    report["output_iso_size_bytes"] = output.stat().st_size
    report["output_iso_sha256"] = sha256(output)
    report_path = output.with_suffix(output.suffix + ".json")
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    return report


def self_test() -> None:
    command = make_command("xorriso", pathlib.Path("/tmp/tree"), pathlib.Path("/tmp/out.iso"), "JOYNEXA_CORE")
    joined = " ".join(command)
    assert "-eltorito-boot boot/etfsboot.com" in joined
    assert "-e efi/microsoft/boot/efisys.bin" in joined
    assert "-iso-level" in command and "-udf" not in command and "-isohybrid-gpt-basdat" in command
    assert "-boot-info-table" not in command
    assert "DISM" not in joined and "ProductKey" not in joined
    print("OK: BIOS/UEFI boot command and safe ISO-builder contract.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-iso", type=pathlib.Path)
    parser.add_argument("--edition", choices=EDITIONS)
    parser.add_argument("--expected-sha256")
    parser.add_argument("--output", type=pathlib.Path)
    parser.add_argument("--xorriso", default="xorriso")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    try:
        if args.self_test:
            self_test()
            return 0
        if not all((args.source_iso, args.edition, args.expected_sha256, args.output)):
            parser.error("--source-iso, --edition, --expected-sha256, and --output are required")
        if len(args.expected_sha256) != 64 or any(c not in "0123456789abcdefABCDEF" for c in args.expected_sha256):
            raise BuildError("--expected-sha256 must contain exactly 64 hexadecimal characters.")
        report = build(args.source_iso, args.edition, args.expected_sha256, args.output, args.xorriso)
        print(json.dumps(report, indent=2))
        return 0
    except (OSError, BuildError, subprocess.SubprocessError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
