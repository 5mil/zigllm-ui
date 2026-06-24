# zigllm-ui

Zig-native UI for the zigllm AI engine. Three tiers, one repo, zero display server dependencies.

## Tiers

| Tier | Name | Rendering | Binary Size |
|---|---|---|---|
| Minimal | `forma` | PSF2 bitmap · `/dev/fb0` / DRM | < 2MB |
| Workbench | `figura` | TTF · DRM/KMS · modular GPU | 2–8MB |
| Full | `visio` | WebGPU · mach · node canvas | ~25MB+ |

## Build

```sh
# forma — bare minimum
zig build -Dui=forma

# forma — with options
zig build -Dui=forma -Dtheme=true -Dnet_stats=true -Dclock=true -Dping=true

# figura — modular workbench
zig build -Dui=figura -Dgpu=true -Dttf=true -Danimate=true -Dimages=true

# visio — full
zig build -Dui=visio

# visio — all modules
zig build -Dui=visio -Dall=true
```

## Architecture

```
zigllm-ui/
├── build.zig           # unified tier + module flag system
├── src/
│   ├── features.zig    # isAvailable(), probe(), capability matrix
│   ├── forma/          # tier entry + forma-exclusive logic
│   ├── figura/         # tier entry + workbench screen
│   ├── visio/          # tier entry + node graph, WASM
│   ├── modules/        # all opt-in modules
│   ├── widgets/        # shared widgets, degrade gracefully
│   ├── screens/        # shared screens
│   └── ipc/            # api_client — identical across tiers
```

## Shared IPC

All tiers connect to `zigllm-api` over `localhost` via the same `ipc/api_client.zig`.
No tier has a hardcoded model or inference dependency.

## Size Budget

- `forma` hard ceiling: **2MB** (enforced in CI)
- `figura` target: **2–8MB** depending on modules
- `visio` no hard ceiling
