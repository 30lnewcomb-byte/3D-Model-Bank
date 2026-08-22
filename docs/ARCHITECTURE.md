# 3D Model Bank Architecture

## System

```text
                         3D MODEL BANK
                              |
              +---------------+----------------+
              |                                |
         Vercel Web/API                    Ori Assistant
              |                                |
              +---------------+----------------+
                              |
                       Model Bank API
                              |
          +-------------------+-------------------+
          |                   |                   |
     File Organizer     Large File Supporter   Model Finder
          |                   |                   |
          +-------------------+-------------------+
                              |
                       Windows Agent
                              |
                    C:\Users\Liam Newcomb\
                       3D Model Bank\
                              |
                         Supabase
                    +---------+---------+
                    |                   |
                 Storage             Postgres
```

## Responsibilities

### Vercel
Hosts the dashboard and API layer. It does not directly access the Windows filesystem.

### Supabase
Stores model files in Storage and model metadata in Postgres.

### Windows Agent
Runs on the user's Windows computer and bridges the cloud service to the local `3D Model Bank` folders. It should eventually start automatically with Windows rather than requiring a PowerShell window to remain open.

### Ori
Acts as the assistant interface. Ori can search the model catalog, request organization actions, request uploads/downloads, find duplicates, and report storage information. File-changing actions go through Model Bank APIs and safety checks instead of giving Ori unrestricted filesystem access.

### Supporters
Specialized subsystems handle jobs that should not clutter the core application:

- **Large File Supporter** — resumable/chunked transfers, retry and integrity verification.
- **Model Finder** — searches metadata and local/cloud state.
- **File Organizer** — categorization, duplicate detection, and proposed organization plans.

## Safety

- Never delete the only copy of a model automatically.
- Never overwrite an existing model silently.
- Cloud uploads are verified before any optional local cleanup.
- Organization changes should support preview/review before destructive moves.
- Secrets remain outside GitHub.
