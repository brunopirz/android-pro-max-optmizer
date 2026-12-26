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
| TECTOY 5029Y (Android 10, 3.9 GB RAM) | Launch times did not change measurably. The real wins came from finding the actual consumers: a cloned-apps profile whose Play Services used ~1.46 GB of RAM and a full CPU core (removed), and one food-delivery app using ~12% CPU in the background (stopped). The constant `load average` of ~25 turned out to be a MediaTek kernel artifact, not real load. Documented as lessons instead of hidden. |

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

### Mirror a cracked-screen phone

Uses [scrcpy](https://github.com/Genymobile/scrcpy). Guides (in Portuguese):

- Linux: `./tools/espelhar-tela-linux.sh` — [docs/espelhar-tela-linux.md](docs/espelhar-tela-linux.md)
- Windows: [docs/espelhar-tela-windows.md](docs/espelhar-tela-windows.md)
- macOS: [docs/espelhar-tela-mac.md](docs/espelhar-tela-mac.md)

### Use the laptop webcam as the phone camera

For your own phone with a broken camera. Needs an unlocked bootloader and root; not yet tested on a device. Guide (in Portuguese): [docs/webcam-como-camera-linux.md](docs/webcam-como-camera-linux.md). Not for identity or liveness checks.

## Safety and disclaimer

Use this only on devices you own or are authorized to modify. Disabling system apps, changing settings, unlocking the bootloader, or flashing a ROM can cause data loss, break apps (banking, carrier), void warranties, or leave a device unbootable. Back up first. You are responsible for what you run. Provided as is, with no warranty (see `LICENSE`).

## Credits and license

Licensed under the MIT License. See [LICENSE](LICENSE).
