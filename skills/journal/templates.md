# Journal Templates

## Journal Template

When creating a new daily entry, use this exact template:

```
---
date: {YYYY-MM-DD}
tags: [journal, domain/*, activity/*]
---

# {YYYY-MM-DD}

## Todos

## Achievements

## Learnings

## In Progress

## Inbox Triage

## Reading / Inspiration

## Reflections
```

## Evergreen Note Template

When creating a new knowledge note, use this exact template:

```
---
title: {Topic Name}
tags: []
created: {YYYY-MM-DD}
updated: {YYYY-MM-DD}
status: seed
---

# {Topic Name}

## Core Concept

## How It Works

## Lessons Learned

## Links
```

## Procedure Template

When creating a new procedure in Obsidian, use this exact template:

```
---
title: {Procedure Name}
tags: [procedure]
scope: {general | project-name}
created: {YYYY-MM-DD}
updated: {YYYY-MM-DD}
confidence: {low | medium | high}
---

# {Procedure Name}

## Rule

{One-sentence actionable rule in imperative mood}

## Why

{What goes wrong without this rule -- grounded in evidence, not theory}

## How to Apply

{When this triggers and what to do -- concrete enough to follow mechanically}

## Evidence Log

- {YYYY-MM-DD}: {learning that led to or reinforced this procedure} ([[YYYY-MM-DD]])
```

**Confidence levels:**
- **low**: Single strong learning or user-declared rule, not yet battle-tested
- **medium**: 2-3 corroborating instances across different days
- **high**: 4+ instances, or a procedure that's been corrected and re-validated

Confidence upgrades happen automatically as evidence accumulates. Downgrades happen when contradicting evidence appears.
