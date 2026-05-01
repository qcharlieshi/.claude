---
name: journal
description: |
  Obsidian interface for journals, todos, and notes. Use when asked to "journal",
  "journal for yesterday", "journal do X", "journal note X", "add a note",
  "write to obsidian", "log this", or invoked as /journal.
allowed-tools:
  - Bash
  - Read
  - Edit
  - Write
  - Grep
  - Glob
  - Agent
---

# /journal — Daily Journal Entry

## Progressive Loading

This skill is split into focused modules. Load only what you need via `Read`:

| File               | Load when                                                           |
| ------------------ | ------------------------------------------------------------------- |
| `obsidian-cli.md`  | First Obsidian operation in this session (read once, reuse)         |
| `daily-sources.md` | DAILY mode — cross-source aggregation (7 data sources)              |
| `templates.md`     | Creating a new journal entry, evergreen note, or procedure          |
| `procedures.md`    | Learnings warrant a procedure check (after writing to ## Learnings) |
| `tagging.md`       | Writing frontmatter tags for any file                               |

All files live in `~/.claude/skills/journal/`.

## Mode Detection

Determine the mode from arguments and conversation context:

```dot
digraph mode {
  "User invokes /journal" [shape=doublecircle];
  "Is it a note?" [shape=diamond];
  "Is it a todo?" [shape=diamond];
  "Has specific message?" [shape=diamond];
  "Has date arg (yesterday, date)?" [shape=diamond];
  "Mid-session with prior work?" [shape=diamond];
  "NOTE mode" [shape=box];
  "TODO mode" [shape=box];
  "MESSAGE mode" [shape=box];
  "DAILY mode" [shape=box];
  "SESSION mode" [shape=box];

  "User invokes /journal" -> "Is it a note?";
  "Is it a note?" -> "NOTE mode" [label="yes: note/add/write prefix\nor specifies Obsidian path"];
  "Is it a note?" -> "Is it a todo?" [label="no"];
  "Is it a todo?" -> "TODO mode" [label="yes: do/todo/task prefix\nor imperative mood"];
  "Is it a todo?" -> "Has specific message?";
  "Has specific message?" -> "MESSAGE mode" [label="yes: past tense\nor achievement"];
  "Has specific message?" -> "Has date arg (yesterday, date)?" [label="no"];
  "Has date arg (yesterday, date)?" -> "DAILY mode" [label="yes"];
  "Has date arg (yesterday, date)?" -> "Mid-session with prior work?" [label="no"];
  "Mid-session with prior work?" -> "SESSION mode" [label="yes"];
  "Mid-session with prior work?" -> "DAILY mode" [label="no, default to today"];
}
```

- **NOTE mode**: `/journal note X`, `/journal add X to Y` — write a note to any Obsidian location
- **TODO mode**: `/journal do X`, `/journal todo X`, or any imperative-mood prompt — adds an LLM-enhanced todo item
- **MESSAGE mode**: `/journal "shipped eval framework"` — classify and append one entry (past tense = achievement)
- **SESSION mode**: `/journal` mid-conversation — synthesize from current session context, including next-step todos
- **DAILY mode**: `/journal for yesterday`, `/journal daily`, or `/journal` at start of conversation — aggregate all sources for the target date, auto-generate todos

## Behavior — All Modes

1. Read `~/.claude/skills/journal/obsidian-cli.md` if this is your first Obsidian operation
2. Resolve the target date (today unless specified: "yesterday" = today - 1, or explicit YYYY-MM-DD)
3. Check if `Journal/{date}.md` exists: `obsidian read path="Journal/{date}.md"`
4. If exists: read it, determine which sections need content
5. If not: read `templates.md`, then create from journal template
6. After populating sections, check for evergreen note opportunities (step 9 below)

## NOTE Mode

Write a note to any location in Obsidian. Skips the daily journal flow entirely.

1. Determine the target location:
   - **Explicit path**: `/journal note Knowledge/Engineering/vllm.md batch scheduling uses...` → append to that file
   - **Folder hint**: `/journal note to inbox: interesting pattern in...` → `Inbox/{auto-title}.md`
   - **No path**: `/journal note X` → defaults to `Inbox/{auto-title}.md`
2. Determine the operation:
   - If target file exists → read it, append to the most relevant section (or bottom if no sections)
   - If target file doesn't exist → read `templates.md`, create with appropriate template (evergreen for `Knowledge/`, plain for `Inbox/`)
3. LLM-enhance the content:
   - Quick thoughts stay quick — don't over-expand a one-liner
   - Longer notes get structured with headers if the content warrants it
   - Add `[[wikilinks]]` to related notes if they exist
   - Read `tagging.md`, auto-tag frontmatter with structured + freeform tags

Examples:

- `/journal note vllm has a new continuous batching mode` → creates `Inbox/vllm-continuous-batching.md`
- `/journal note Knowledge/Engineering/adk.md the callback system supports...` → appends to existing note
- `/journal note to inbox: look into whether istio supports grpc reflection` → `Inbox/istio-grpc-reflection.md`

## TODO Mode

1. LLM-enhance the user's prompt into a clear, actionable todo item:
   - Keep the user's intent but sharpen the language
   - Add project/repo context if inferrable from conversation or CWD
   - Use checkbox format: `- [ ] **project**: description`
2. Append to the `## Todos` section of today's journal entry

Examples:

- `/journal do finish the JWT auth PR` → `- [ ] **front**: Finish and land JWT Bearer auth PR for access-control-service (#19250)`
- `/journal todo write eval tests for create agent` → `- [ ] **lilt-mcp**: Write E2E evaluation tests for create_agent content lifecycle pipeline`

## MESSAGE Mode

1. Classify the message as Achievement, Learning, or In Progress
2. Append to the appropriate section
3. If the message implies a completed todo, check `## Todos` and mark it done (`- [x]`) if a matching item exists

## SESSION Mode

1. Synthesize from the current conversation context:
   - What was accomplished? → Achievements
   - What was learned? → Learnings
   - What's still in flight? → In Progress
   - What are logical next steps? → Todos
   - Exploratory/rubber-duck sessions (brainstorming, architecture debates, tradeoff analysis, "what if" discussions) where no code was shipped → Reading / Inspiration or Reflections

## DAILY Mode

Read `~/.claude/skills/journal/daily-sources.md` for full cross-source aggregation instructions (7 data sources + synthesis).

## Evergreen Notes (All Modes)

1. Check if any learnings warrant an evergreen note:
   - `obsidian search query="topic" path=Knowledge` for existing related notes
   - If a related note exists, append the learning
   - If no related note exists and the learning is standalone-worthy, read `templates.md` and create a seed note
2. Add `[[wikilinks]]` between the journal entry and any referenced evergreen notes

## Procedures (All Modes)

After writing learnings, read `~/.claude/skills/journal/procedures.md` for the procedure lifecycle (creation, scoping, dual-write protocol).

## Rules

- NEVER overwrite existing content — only append to sections
- Keep the bar high: only journal things worth remembering
- Use `[[wikilinks]]` for cross-references between journal and knowledge notes
- Achievements = shipped/completed. Learnings = technical insights. In Progress = active work.
- When appending to an existing section, add a blank line before new bullets if section already has content
- Knowledge notes live in `Knowledge/Engineering/` (technical) or `Knowledge/Concepts/` (patterns/mental models)
- In DAILY mode, always attribute entries to their source project for scannability
- Prefer session summaries over raw git commits — commits are evidence, summaries are context
- If a day had no meaningful activity across all sources, say so rather than padding
- **Todos** use checkbox format: `- [ ] **project**: description` (or `- [x]` when done)
- In TODO mode, LLM-enhance the user's prompt — sharpen language, add project context, but preserve intent
- Carry-forward looks back up to 3 days for uncompleted todos; older items are assumed abandoned
- Dedup todos across sources: if a Jira ticket matches a git branch or PR, keep one entry with the richest context
- When an Achievement matches an open todo, auto-mark the todo as `- [x]` done
- **Procedures** require 2+ corroborating learnings before creation (unless user explicitly requests)
- When contradicting evidence appears, update the procedure — don't delete it. The evidence log is the audit trail.
- Always dual-write procedures: Obsidian (`Knowledge/Procedures/`) + Claude memory (`~/.claude/memory/procedure_*.md`)
- Procedure confidence auto-upgrades with evidence; downgrades require contradicting evidence, not just time
- Project-scoped procedures promote to general when the same pattern appears in 2+ projects
