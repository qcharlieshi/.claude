# Procedures -- Evolving Heuristics

Procedures are **actionable rules** that evolve from patterns across journal entries. They live in two places:
- `Knowledge/Procedures/` in Obsidian (human-readable, editable)
- `~/.claude/memory/` as feedback-type memories (auto-loaded by Claude in future sessions)

## When to Create a Procedure

After writing learnings, check if the current learning **reinforces or contradicts** an existing pattern:

1. Search `Knowledge/Procedures/` for related procedures
2. If a related procedure exists:
   - **Reinforces**: Append the new evidence (date + learning) to `## Evidence Log`
   - **Contradicts**: Add the contradicting evidence and update the rule in `## Rule` -- procedures are meant to self-correct
   - Bump `updated` in frontmatter
3. If no related procedure exists but the learning echoes something seen before:
   - Search recent journal entries (last 2 weeks) for similar learnings
   - If 2+ related learnings found -> propose a new procedure to the user
   - If only 1 occurrence -> too early, let it accumulate
4. If the user explicitly says "remember this" or "always do X" -> create immediately, no pattern threshold needed

## Procedure Scoping

- **General** (no project tag): Applies everywhere. E.g., "When refactoring retrieval paths, regression-test with real queries"
- **Project-scoped** (tagged): Applies to a specific repo/project. E.g., "lilt-mcp: always run eval tests after changing agent instructions"
- Scope is inferred from the learning's source. If it came from a specific project's commits, default to project-scoped. Promote to general when the same pattern appears across 2+ projects.

## Dual-Write Protocol

When creating or updating a procedure:
1. **Obsidian** (`Knowledge/Procedures/{procedure-name}.md`): Full procedure with evidence log
2. **Claude memory** (`~/.claude/memory/procedure_{name}.md`): Compact version as a feedback-type memory

The Claude memory version should be concise -- just the rule + why + how to apply. The Obsidian version has the full evidence trail.

When a procedure is updated (reinforced or corrected), update BOTH locations.
