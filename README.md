# 3D Model Bank

A personal 3D-model archive and routing system for Windows.

## Vision

3D Model Bank separates the **software** from the **model storage**:

- **PowerShell client** — watches local routing folders and sends files to the bank.
- **Vercel** — hosts the web/API layer.
- **Supabase Storage** — stores the actual 3D files.
- **Supabase Postgres** — stores metadata such as filename, type, size, tags, and timestamps.

GitHub stores the source code only. Actual 3D model files should not be committed to this repository.

## Planned routing

```text
3D Model Bank/
├── To Cloud/       # Upload files to the cloud bank
├── Keep Local/     # Leave files on the laptop
├── From Cloud/     # Download archived models here
└── Errors/         # Files that could not be processed
```

The first milestone is a safe local PowerShell router. Cloud upload/download comes after the local workflow is proven.

## Supported model types

Initial extensions:

`.stl`, `.3mf`, `.obj`, `.step`, `.stp`, `.gcode`, `.amf`, `.ply`, `.off`, `.glb`, `.gltf`, `.blend`, `.fbx`

## Safety principles

- Never delete the original until a cloud upload has been positively verified.
- Never overwrite an existing model silently.
- Unknown file types are not moved automatically.
- Secrets and API keys never belong in Git.
- Every automated action should be logged.
