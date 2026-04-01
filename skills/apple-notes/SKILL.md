---
name: apple-notes
description: |
  Manage Apple Notes via the `memo` CLI on macOS (create, view, edit, delete, search, move, and export notes).
  Use when a user asks to add a note, list notes, search notes, or manage note folders.
allowed-tools:
  - Bash
---

# Apple Notes CLI

Use `memo` to manage Apple Notes and Reminders from the terminal.

## Setup

- Install (Homebrew): `brew tap antoniorodr/memo && brew install antoniorodr/memo/memo`
- macOS-only; if prompted, grant Automation access to Notes.app.

## Interactivity Warning

Several `memo` commands use interactive prompts (fuzzy finders, editors) that require a TTY.
Claude can only run **non-interactive** commands directly. For interactive commands, suggest
the user run them via `! memo notes -a` (the `!` prefix runs in their terminal).

### Non-interactive (safe to run directly)

| Command | Description |
|---|---|
| `memo notes` | List all notes |
| `memo notes -f "Folder"` | Filter notes by folder |
| `memo notes -v N` | View content of note N (by index from list) |
| `memo notes -fl` | List all folders and subfolders |
| `memo notes -nc` | Bypass cache, fetch fresh from Notes.app |
| `memo rem` | List all reminders |

### Interactive (suggest user runs via `!` prefix)

| Command | Description |
|---|---|
| `memo notes -s` | Fuzzy search (interactive prompt) |
| `memo notes -a` | Add a note (opens editor) |
| `memo notes -e` | Edit a note (interactive selection) |
| `memo notes -d` | Delete a note (interactive selection) |
| `memo notes -m` | Move a note (interactive selection) |
| `memo notes -ex` | Export a note (interactive selection) |
| `memo rem -a` | Add a reminder (interactive) |
| `memo rem -e` | Edit a reminder (interactive) |
| `memo rem -d` | Delete a reminder (interactive) |
| `memo rem -c` | Complete a reminder (interactive) |

## Workflow Tips

- To find a note: run `memo notes` to get the list, then `memo notes -v N` to read it.
- To narrow results: use `memo notes -f "Folder"` first, then `-v N` on the filtered list.
- Combine `-f` and `-v`: `memo notes -f "Work" -v 1` to view the first note in "Work".

## Limitations

- Cannot edit notes containing images or attachments.
- macOS-only, requires Apple Notes.app to be accessible.
- For automation, grant permissions in System Settings > Privacy & Security > Automation.
