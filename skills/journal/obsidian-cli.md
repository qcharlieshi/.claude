# Obsidian CLI Reference (Fallback Only)

> **Default: edit vault files directly** with `Read`, `Edit`, `Write`, and `rg` at `/Users/qcharlieshi/Library/Mobile Documents/iCloud~md~obsidian/Documents/Default/`. iCloud syncs the writes to other devices.
>
> Reach for this CLI **only** when you need Obsidian's templating engine — e.g., creating a fresh daily note that should pick up Templater frontmatter and section scaffolding, or property reads that respect Obsidian's parser. For all other ops (read, append, search, list, frontmatter writes you can express as plain YAML), direct file operations are simpler and faster.

Requires Obsidian to be running. Filter stderr noise with `2>&1 | grep -v FATAL`.

## Core Commands

```bash
# Read a file
obsidian read path="Journal/2026-03-31.md"

# Create a file (use overwrite flag to replace)
obsidian create path="Journal/2026-03-31.md" content="..." [overwrite]

# Append to a file (adds to end)
obsidian append path="Journal/2026-03-31.md" content="..."

# Prepend to a file (adds to beginning)
obsidian prepend path="Journal/2026-03-31.md" content="..."

# List files in a folder
obsidian files folder=Journal

# Search vault
obsidian search query="text" [path=folder] [limit=N]

# Search with matching line context
obsidian search:context query="text" [path=folder] [limit=N]

# Daily note operations
obsidian daily:read
obsidian daily:append content="..."
obsidian daily:path

# Recently opened files
obsidian recents

# List/filter tasks
obsidian tasks [todo] [done] [path=folder] [daily]

# Read/set frontmatter properties
obsidian property:read name="tags" path="file.md"
obsidian property:set name="tags" value="[journal, domain/nvim]" path="file.md"
```

## Section-Targeted Writes

To append content under a specific heading (e.g., `## Achievements`):

1. `obsidian read path="file.md"` -- get current content
2. Find the target heading and the next heading after it
3. Insert new content between them
4. `obsidian create path="file.md" content="..." overwrite` -- write back

## Notes

- Use `\n` for newlines in `content=` values
- Quote values with spaces: `name="My Note"`
- All commands accept `vault=Name` to target a specific vault (omit for default)
- Vault path: `/Users/qcharlieshi/Library/Mobile Documents/iCloud~md~obsidian/Documents/Default`
