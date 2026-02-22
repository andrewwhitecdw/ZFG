# only-opencode

A minimal container that runs **only** the OpenCode CLI. Fork of ZFG (Zero Fugazis Linux) stripped down to a single purpose: providing a locked-down environment for OpenCode.

## Features

- **Single-purpose container**: Only OpenCode CLI is available
- **Configurable**: Mount your OpenCode config from host
- **Minimal attack surface**: No shell access, no package managers, no extras
- **Container-based**: Runs in Docker/Podman

## Quick Start

```bash
./build.sh
./run.sh
```

## Configuration

Mount your OpenCode config directory:

```bash
docker run -it --rm \
    -v ~/code/personal/dotfiles/conf/opencode:/home/opencode/.config/opencode:ro \
    -v ~/.local/share/opencode:/home/opencode/.local/share/opencode \
    only-opencode
```

## Architecture

```
only-opencode/
├── Containerfile      # Multi-stage build (Go builder + minimal runtime)
├── entrypoint.sh      # Blocks all non-opencode commands
├── build.sh           # Build script
├── run.sh             # Run script with config mounts
└── README.md
```

## Security Model

1. **Entrypoint enforcement**: Blocks any command other than `opencode`
2. **Non-root user**: Container runs as `opencode` user
3. **Minimal base**: Debian bookworm-slim with only essential deps
4. **Read-only config**: Config mounted read-only by default

### Future: Policy Engine (Phase 2)

Planned enhancements:
- Wayland Kiosk mode with no other terminals
- seccomp/AppArmor profiles
- PID namespace isolation

## Building from Source

```bash
docker build -t only-opencode -f Containerfile .
```

## License

[MIT License](LICENSE)
