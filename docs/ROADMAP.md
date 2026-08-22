# 3D Model Bank Roadmap

This roadmap is intentionally capability-based rather than version-based. The goal is to keep shipping useful pieces without turning the project into an endless version-number exercise.

## Core
- [x] Repository and project vision
- [x] Architecture document
- [x] Supabase Postgres `models` schema
- [ ] Supabase Storage bucket and policies
- [ ] Vercel web application
- [ ] Vercel/Supabase environment configuration

## Local Agent
- [x] Existing local routing concept
- [ ] Convert the watcher into a proper Windows background agent
- [ ] Auto-start with Windows
- [ ] Watch `To Cloud`, `Keep Local`, `From Cloud`, and `Errors`
- [ ] Reliable queue/state persistence
- [ ] Upload verification before cleanup
- [ ] Offline/reconnect handling

## Large File Supporter
- [ ] File-size based routing
- [ ] Resumable/chunked uploads
- [ ] Retry failed transfers
- [ ] Verify size/checksum after upload
- [ ] Resume interrupted transfers

## Model Intelligence
- [ ] Search by filename/type/status
- [ ] Tags and categories
- [ ] Duplicate detection
- [ ] Model metadata inspection
- [ ] Organization proposals
- [ ] Review-before-move workflow

## Ori
- [ ] Ori model-bank API tools
- [ ] Search models
- [ ] Find local/cloud copies
- [ ] Request uploads/downloads
- [ ] Request organization actions
- [ ] Storage/reporting queries
- [ ] Safe action confirmations
- [ ] Audit log of Ori actions

## Dashboard
- [ ] Connection status
- [ ] Model library
- [ ] Search/filter
- [ ] Upload queue
- [ ] Large-transfer progress
- [ ] Storage usage
- [ ] Organization review screen
- [ ] Ori controls

## Safety
- Never silently overwrite a model.
- Never delete the only copy automatically.
- Verify cloud uploads before optional local cleanup.
- Keep secrets out of GitHub.
- Log automated actions.
- Require review/confirmation for potentially destructive organization actions.
