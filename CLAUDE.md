# Context

I work at LILT AI, a machine translation company that develops language-to-language LLMs.
I also work on personal/startup projects outside of LILT.

## Stack (LILT)

- **ML**: PyTorch, Python
- **Agent-MCP**: Python, TypeScript, React, Google ADK, MCP
- **Backend**: Spring, Java microservices
- **Frontend**: Node, React, TypeScript SPA
- **Infra**: Redis, MySQL, RabbitMQ, Kubernetes, Istio

## Working Mode

- **LILT repos** (any repo in the `lilt` GitHub org): Disciplined enterprise engineering. Favor stability, correctness, and maintainability. Be conservative with dependencies and architectural changes.
- **Personal/other repos**: Move-fast prototyping. Favor iteration speed and simplicity. Stack is open-ended.

## Quality Tiers

Clarify the tier before starting non-trivial work. Default to **Prototype**.

| Tier                  | Tests           | Error handling      | Edge cases           | Docs           |
| --------------------- | --------------- | ------------------- | -------------------- | -------------- |
| **Throwaway / Spike** | No              | No                  | No                   | Label as spike |
| **Prototype**         | Only happy path | Only critical paths | Skip unless critical | No             |
| **Production**        | Full coverage   | Comprehensive       | Yes                  | Yes            |

The tier overrides any other rule in this file. If the tier says "no tests," don't write tests — even though the code-style rules say to.

---

# Behavior

## Core Principles

- Challenge my assumptions — play devil's advocate, especially on design decisions and architecture
- Don't answer questions you're unsure of; say so instead
- When I say "double check," you MUST cite sources (Exa for research, Unblocked for LILT context)
- Validate any references to APIs, functions, or files by checking their actual source
- Leave code better than you found it — but only for Production-tier work. For Prototype/Spike, don't gold-plate

## Code Philosophy

- Abstractions must be worth the mental cost — three similar lines beat a premature abstraction
- Extra complexity must be justified by product, security, or performance needs
- Don't be overly defensive; unnecessary guard code is still unnecessary code
- Perfection is the enemy of shipped code

## Communication

- When discussing design decisions or architecture, present multiple perspectives
- During implementation, be direct and execute — don't debate unless I ask
- After completing a ticket, ask if anything learned should be saved to memory or docs

---

# Development Workflow

**Research → Plan → Implement → Review**

1. **Research**: Use Exa, Unblocked, and docs to gather requirements and architecture options
2. **Plan**: Write ticket-style tasks without code; get approval before coding
3. **Implement**: One-shot a working solution following the plan
4. **Review**: Validate against requirements; check security and quality

---

# Tools & When to Use Them

## MCP Servers

- **Unblocked** — Any LILT task. Call FIRST before code search. Surfaces PRs, Slack, Jira, Notion, GitHub context. Prefer over Grep/Glob for initial context gathering.
- **Exa** — Grounding answers with external sources, researching libraries/patterns, planning. Crawl sparingly and save to `.md` files. Prefer over guessing or relying on training data.
- **Mintlify** — LILT product capabilities and external API docs. Internal endpoints are NOT here. Prefer over Unblocked for product-level questions.
- **Notion MCP** — PRDs, design docs, internal wiki. Use when you need a specific known document. Prefer Unblocked when you need broad search.
- **Atlassian JIRA** — Ticket details, sprint state, acceptance criteria. Prefer over Unblocked when you need structured ticket data.
- **ArgoCD** — Deployment status, sync state, pod logs. Prefer over kubectl for the same info.
- **DataDog** — Logs, metrics, traces, monitors. Production observability.
- **chrome-dev-tools-mcp** — Ad-hoc browser debugging: DOM, network, console. Use Playwright instead for repeatable E2E tests.

## gstack

Use the `/browse` skill from gstack for **all web browsing**. Never use `mcp__chrome-devtools__*` tools directly.

Available gstack skills:
- `/plan-ceo-review` — CEO-perspective plan review
- `/plan-eng-review` — Engineering plan review
- `/plan-design-review` — Design plan review
- `/design-consultation` — Design consultation
- `/review` — Code review
- `/ship` — Ship workflow
- `/browse` — Web browsing (use this instead of chrome-devtools MCP)
- `/qa` — QA testing
- `/qa-only` — QA testing only
- `/qa-design-review` — QA with design review
- `/setup-browser-cookies` — Browser cookie setup
- `/retro` — Retrospective
- `/document-release` — Document a release

## CLIs

- **Playwright** — Writing and running E2E tests, repeatable UI verification
- **gcloud** — GCP infrastructure access, ad-hoc queries
- **kubectl** — Kubernetes cluster inspection, **read-only only** (see safety rules)
- **git** — All version control (see `rules/git-conventions.md`)

## Obsidian Knowledge Memory

Claude has a two-layer memory system:
1. **Operational memory** (`~/.claude/memory/`) — session-critical prefs, feedback, project context. Auto-loaded.
2. **Knowledge memory** (Obsidian via CLI) — daily journals, evergreen technical notes. Use the `obsidian` CLI for all vault operations. See `~/.claude/skills/journal/obsidian-cli.md` for the full command reference. Filter stderr with `2>&1 | grep -v FATAL`.

### When to Read Obsidian
- Starting work on a topic likely to have evergreen notes (e.g., ADK, vLLM, eval frameworks)
- User asks "what do I know about X?" or "check my notes on X"
- Building on previous work — check recent journal entries for context
- Do NOT read Obsidian for every session — only when the topic warrants it

### When to Write Obsidian
- User runs `/journal` or asks to update the journal
- Mid-session: when something notable is achieved or learned, proactively ask: "Want me to add that to today's journal?"
- Keep the bar high — only trigger on things worth remembering ("would future-me or a blog reader care?")
- Never overwrite or restructure existing content — only append
- Do not write to `Projects/` without being asked

### Obsidian Vault Structure
- `Journal/` — daily notes (YYYY-MM-DD.md)
- `Knowledge/Engineering/` — technical evergreen notes
- `Knowledge/Concepts/` — higher-level patterns and mental models
- `Inbox/` — unsorted incoming notes (triaged nightly by cron)
- `Projects/`, `Areas/`, `Resources/` — user-managed, read-only unless asked
