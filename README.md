# Zero Fugazis Linux (ZFL)

**Zero Fugazis Given (ZFL)** is an experimental Linux system that takes "Zero Fudge Given" to a new level of control and reproducibility. In true _Fugazi_ spirit, this distro says a polite "no" to traditional package managers and instead leverages a strictly declarative, source-first, and next-generation approach to system composition.

> **Fugazi:** A courteous way to say “Zero **\_** Given Linux”—focused on autonomy, reproducibility, and giving you back control over every byte in your system.

---

## Features

- **Package Manager-Free:** No `apt`, `dnf`, `pacman` or similar. All system and user tools are defined declaratively and compiled directly from upstream source using only `gcc`, `rust`, and `cargo`.
- **Reproducible and Declarative:** Define ALL tools, binaries, and configs in a single manifest: rebuild, audit, and modify at will.
- **Incremental and Optimized:** Only builds (and re-builds) what you request, for your hardware.
- **Upcoming:**
  - **BtrFS Immutable Filesystem:** Core system booted from a read-only BtrFS snapshot—immutable and robust by design.
  - **OverlayFS for Userland:** Write changes and run tools/layers or container systems (e.g. Distrobox) atop a pristine root.
  - **Integrated Extensive Dotfiles:** System-wide and per-user dotfile strategy for easy customization.

---

## Philosophy

1. **Source First:** EVERYTHING built from source wherever possible.
2. **Declarative:** A single manifest gives you a predictable, reproducible system state.
3. **Toolchain Only:** No traditional package managers; just modern compilers (`gcc`, `cargo`).
4. **Maximal Control:** You decide what is installed and how it's configured.
5. **Educational:** Learn every component; no black boxes.
6. **Expandable:** Mining the best of current Linux, ready to incorporate new innovations.

---

## Repository Structure

```
zfl/
├── installer.sh                # Main experimental install/build script
├── zfl-tools/                  # TODO: Companion repo: userland toolchain & environments
│   ├── manifest.txt
│   ├── install.sh
│   ├── configs/
│   ├── scripts/
│   ├── patches/
│   └── docs/
└── README.md
```

---

## Getting Started

### 1. Build the ZFL Base System

```
git clone https://github.com/yourname/zfl.git
cd zfl
./installer.sh
```

### 2. Add Modern Userland Tools

```
cd zfl-tools
./install.sh --target "$HOME/ZFL/root" --category all
```

### 3. Run Your Own ZFL

```
qemu-system-x86_64 -hda disk.img -m 4G -enable-kvm
```

On boot you'll land in a reproducible, source-first system—ready for hacking, config, or automation.

---

## Updates

ZFL does not use a package manager. Updates are handled via periodic automated checks (via `cron`) against upstream sources. Update the manifest or run the install script with `--force` to rebuild any tools as needed:

```
./install.sh --target "$HOME/ZFL/root" --force
```

Daily checks can be configured to notify users of new upstream releases.

---

## Why "Fugazi"?

A _Fugazi_ system is polite but principled: it eschews compromises and delivers you a bare-metal, deeply auditable Linux experience.

---

## Experimental Status & Caveats

- This project is experimental. Expect sharp edges, fast-evolving components, and some manual troubleshooting.
- Not recommended for mission-critical production use yet.
- Best for power users, tinkerers, and those who want to understand every layer of their OS.

---

## Roadmap

- [ ] Immutable root with BtrFS snapshots
- [ ] OverlayFS-based ephemeral layers
- [ ] Integration with Distrobox/containers
- [ ] Automated dotfile sync and management
- [ ] Community-driven tool manifest expansion

---

## Contributing

Patches, build recipes, and documentation improvements are welcome! Open an issue or submit a pull request with your ideas.

---

## License

[MIT License](LICENSE)
