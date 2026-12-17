# Android Pro Max Optimizer

A [Claude Code](https://claude.com/claude-code) skill that helps you speed up and clean up Android phones and tablets over ADB. It always asks how far you want to go before touching the device, from read-only diagnostics to reversible tweaks and app cleanup, and it measures before and after instead of promising gains.

> **Language note:** the skill's instructions and reference files are written in Brazilian Portuguese, and it answers in the user's language.

## What it does

- **Diagnoses** the device (hardware, memory, storage, battery, apps, key settings) with a read-only script.
- **Applies reversible tweaks:** animation scales, background-work settings, ART compilation (`speed-profile`), cached-process limits.
- **Cleans up apps** with `pm disable-user`, always from a list you approve, with a one-line undo for every change.
- **Backs up media** (photos, videos, audio) to your PC with resume, size verification, and optional deletion of *only* verified files.
- **Benchmarks app launch times** before and after, using medians of three cold starts.
- Optional, for advanced users: bootloader unlock, custom ROM, root, kernel and overclock guidance. These are risky and always require explicit confirmation.
- Also includes a camera improvement guide and a PS1 emulator setup (you supply your own game file; the skill never downloads games or BIOS images).

## Principles

- **Ask before acting.** An interview comes first; nothing on the device changes before it.
- **Every authorization is narrow.** Destructive steps (wiping data, unlocking the bootloader, flashing, deleting media) need a specific confirmation.
- **Measure, keep only what helps.** Original values are logged first, and changes that don't improve the measurement are reverted.
- **Say only what was verified.** Honest limits are part of the report.
- **Refuses to bypass protections** on devices that are not yours (screen lock, FRP, MDM, carrier lock, IMEI).

## Real results (measured)

| Device | Result |
|---|---|
| Moto G 5S (Android 8.1, 1.9 GB RAM) | 99 app cold start ~12.6 s to ~5 s; Instagram Lite ~14% faster; Settings unchanged. 42 pre-installed apps disabled and survived a reboot. |
| TECTOY 5029Y (Android 10, 3.9 GB RAM) | **No measurable gain.** The bottleneck was memory pressure and Google Play Services, not the usual tweaks. Documented as a lesson instead of hidden. |

Lessons learned from real runs (USB drops, missing `awk` on Android 8.1, dexopt skewing measurements after a reboot, lock screen breaking benchmarks, and more) live in `skills/android-optimizer/references/lessons.md`.

## Repository layout

```text
skills/android-optimizer/
  SKILL.md                 entry point and workflow
  references/              per-stage guides (data, tweaks, apps, ROM, root, camera, PS1, lessons, devices)
  scripts/                 diagnose.sh, launch-bench.sh, media-backup.py and helpers
  evals/                   behavior checks for the skill
docs/                      case studies from the upstream project
install.ps1 / install.sh   copy the skill to ~/.claude/skills
```

## Install

Requires [Claude Code](https://claude.com/claude-code), ADB (Android platform-tools), and a phone with USB debugging enabled.

```text
# Windows
powershell -File install.ps1

# Linux / macOS
sh install.sh
```

This copies `skills/android-optimizer` to `~/.claude/skills/android-optimizer` (without `evals`). Restart Claude Code, connect the phone, and ask something like "my Android phone is slow" or "debloat my phone".

### Media backup on its own

```text
python skills/android-optimizer/scripts/media-backup.py --serial <serial> --dest <folder>
python skills/android-optimizer/scripts/media-backup.py --serial <serial> --dest <folder> --verify-only
python skills/android-optimizer/scripts/media-backup.py --serial <serial> --dest <folder> --delete-verified
```

`--delete-verified` removes only files whose size matches the copy on your PC, and refuses to delete anything while some files are unverified. Verification compares paths and sizes, not checksums, so keep a second copy of anything important.

## Safety and disclaimer

Use this only on devices you own or are authorized to modify. Disabling system apps, changing settings, unlocking the bootloader, or flashing a ROM can cause data loss, break apps (banking, carrier), void warranties, or leave a device unbootable. Back up first. You are responsible for what you run. Provided as is, with no warranty (see `LICENSE`).

## Credits and license

Derived from [cavaleiro-ai/android-optimizer](https://github.com/cavaleiro-ai/android-optimizer) (MIT). The upstream code was reviewed before use: no network access beyond the F-Droid index, no obfuscation, no remote execution. Changes in this fork:

- `scripts/media-backup.py`: resumable media backup with verification and verified-only deletion.
- `scripts/launch-bench.sh`: works without `awk` (missing on Android 8.1), flags suspicious sub-150 ms launches, and warns when dexopt is running.
- New and expanded references: measuring correctly, low or dead battery devices, devices owned by someone else, authorization drops, and `devices.md` with models already tested.

Licensed under the MIT License. See [LICENSE](LICENSE).
