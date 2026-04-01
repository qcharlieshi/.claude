# DAILY Mode -- Cross-Source Aggregation

Gather data from ALL sources in parallel, then synthesize.

## Source 1: Claude Session Logs

Scan `~/.claude/projects/*/sessions-index.json` for sessions active on the target date.

```bash
# Find all session index files
find ~/.claude/projects -name "sessions-index.json" -maxdepth 2

# For each, extract sessions matching the target date by comparing
# created/modified timestamps against the target date range
```

For matching sessions, extract:
- `summary` -- what the session was about
- `firstPrompt` -- what triggered it
- `projectPath` -- which project
- `messageCount` -- how substantial was the session

Classify each session by type based on summary + firstPrompt:
- **Implementation sessions** (commits, PRs, code changes) -> Achievements / In Progress
- **Debugging sessions** (fix, bug, error, investigate) -> Learnings
- **Exploratory/rubber-duck sessions** (brainstorming, architecture, "what if", design discussions, tradeoff analysis, no code output) -> Reading / Inspiration or Reflections

Rubber-duck sessions are valuable -- they capture thinking that doesn't show up in git. Summarize the key ideas explored and any conclusions reached. These sessions often have high message counts but no associated commits.

**Do NOT read full conversation JSONL files** -- summaries + firstPrompt are sufficient. Only read the JSONL if summary is missing and the session had >5 messages.

## Source 2: Git Activity Across Repos

Scan commits from the target date across all repos:

```bash
# First, get the user's git identity
GIT_USER=$(git config user.name)
GIT_EMAIL=$(git config user.email)

# Scan all repos, filtering to user's own commits only
for dir in ~/lilt/*/ ~/code/*/ ~/.config/nvim; do
  if [ -d "$dir/.git" ]; then
    repo=$(basename "$dir")
    commits=$(git -C "$dir" log --all \
      --author="$GIT_USER\|$GIT_EMAIL" \
      --after="{date}T00:00:00" --before="{next_day}T00:00:00" \
      --oneline --format="%h %s (%ai)" 2>/dev/null)
    if [ -n "$commits" ]; then
      echo "=== $repo ==="
      echo "$commits"
      echo ""
    fi
  fi
done
```

**Critical: Always filter by `--author`** -- without this you'll journal the entire team's work. Use `git config user.name` and `git config user.email` for the filter.

Extract: repo names, commit messages, what was shipped vs WIP.

## Source 3: Obsidian Notes

Check for any Obsidian activity on the target date:
- `obsidian recents` -- recently opened/modified files
- `obsidian daily:read` -- check if a daily note already has partial content
- `obsidian search query="{date}" path=Journal` -- any notes referencing that date

## Source 4: Existing Journal Entries

If `/journal "message"` was used earlier that day, the entry may already have content.
Read it first to avoid duplicating what's already journaled.

## Source 5: Todo Carry-Forward

Check the previous day's journal entry (and up to 3 days back if missing) for uncompleted todos:
- Read `Journal/{prev_date}.md` and extract any `- [ ]` items from `## Todos`
- Carry forward uncompleted items to today's entry (prefix with origin date if >1 day old)
- Do NOT carry forward items that appear in today's Achievements (they got done)

## Source 6: Jira Assigned Tickets

If Jira MCP or Unblocked is available, check for tickets assigned to the user:
- Open tickets in current sprint with status != Done
- Tickets updated on the target date
- Format as todos: `- [ ] **ENG-XXXXX**: ticket summary`
- Skip tickets already represented by git commits (avoid duplication)

## Source 7: Open PR Reviews

If GitHub CLI (`gh`) is available:
```bash
# PRs authored by user that are open and need attention
gh pr list --author="@me" --state=open --json title,number,repository,updatedAt

# PRs where user is requested reviewer
gh pr list --search "review-requested:@me" --state=open --json title,number,repository
```
- Format authored PRs needing action as todos: `- [ ] **repo**: Land PR #N -- title`
- Format review requests as todos: `- [ ] **repo**: Review PR #N -- title`

## Synthesis

After gathering all sources, deduplicate and synthesize:

- **Achievements**: Shipped features, merged PRs, completed tasks (from git commits + implementation sessions)
- **Learnings**: Technical insights, debugging discoveries, architecture decisions (from debugging sessions + code review)
- **In Progress**: Sessions without clear completion, WIP branches, ongoing threads
- **Todos**: Auto-generated from carry-forward + Jira + open PRs + logical next steps from In Progress items
- **Reading / Inspiration**: Ideas explored in rubber-duck/exploratory sessions -- key questions asked, alternatives considered, conclusions reached. These are sessions with high message counts but no associated commits.
- **Reflections**: Meta-observations about process, workflow, or decision-making that emerged during the day
- Group by project/repo when multiple projects were touched
- Use `[[wikilinks]]` to link to relevant Obsidian notes if they exist
- Prefix entries with the project/repo name in bold for scannability: `- **lilt-mcp**: Shipped retry logic for translation pipeline`
