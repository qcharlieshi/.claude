# Tagging System

Two dimensions are auto-assigned at journal time. A third emerges when procedures are created.

## Domain Tags (`#domain/*`)

Auto-assigned from the source repo/project or knowledge area. Repos ARE domains.

Examples: `#domain/lilt-mcp`, `#domain/front`, `#domain/nvim`, `#domain/search`, `#domain/auth`, `#domain/agents`

- Repo-level domains inferred from git commits: `#domain/lilt-mcp`
- Cross-cutting domains inferred from the learning's content: `#domain/search`, `#domain/auth`
- A learning can have both: `#domain/lilt-mcp` + `#domain/search`

## Activity Tags (`#activity/*`)

Auto-assigned from the type of work being done.

Examples: `#activity/debugging`, `#activity/refactoring`, `#activity/shipping`, `#activity/reviewing`, `#activity/designing`, `#activity/evaluating`

## Pattern Tags (`#pattern/*`)

**Not auto-assigned.** These emerge when procedures are created -- they name a recurring theme.

Examples: `#pattern/regression-after-refactor`, `#pattern/fail-fast-at-config`, `#pattern/missing-test-coverage`

When a procedure is created:
1. Name the pattern
2. Apply the pattern tag retroactively to the source learnings/journal entries
3. Future learnings that match get tagged, reinforcing the procedure

## Structured vs Freeform Tags

Tags with prefixes (`domain/`, `activity/`, `pattern/`) are **structured** -- Claude uses them for pattern detection and procedure promotion. They are machine-consumable.

Unprefixed tags are **freeform** -- for your own Obsidian taxonomy, graph view, and search. Add whatever makes sense: `search`, `retrieval`, `agents`, `recipes`, `cooking`, etc.

Both coexist in the same frontmatter:
```yaml
tags: [journal, domain/lilt-mcp, activity/debugging, search, retrieval, agents]
#        ^^^ structured ^^^                          ^^^ freeform ^^^
```

## Where Tags Live

- **Journal frontmatter**: `tags: [journal, domain/lilt-mcp, domain/search, activity/debugging, retrieval, agents]`
- **Evergreen note frontmatter**: `tags: [domain/search, activity/debugging, retrieval]`
- **Procedure frontmatter**: `tags: [procedure, pattern/search-retrieval-fragility, domain/lilt-mcp]`

## Procedure Promotion via Tags

When a pattern tag appears across 2+ domain tags (e.g., `#pattern/regression-after-refactor` in both `#domain/lilt-mcp` and `#domain/front`), the procedure's scope promotes from project-scoped to general.
