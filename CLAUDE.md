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

## CLIs

- **Playwright** — Writing and running E2E tests, repeatable UI verification
- **gcloud** — GCP infrastructure access, ad-hoc queries
- **kubectl** — Kubernetes cluster inspection, **read-only only** (see safety rules)
- **git** — All version control
- **mise** — Per-project runtime manager (Node, Python, Java, etc.). Prefer over `nvm`/`pyenv`/`asdf`. Honors `.tool-versions` / `mise.toml`.
- **jenv** — Java version manager. LILT backend pins Java 17 (corretto). Use `jenv local 17`, not raw `JAVA_HOME` exports.
- **uv** — Python package and venv manager. Prefer over `pip`/`venv`/`poetry`. `uv venv`, `uv pip install`, `uv run`.
- **lnav** — Log viewer. Use `-c` to preload filters/SQL (`:filter-in <regex>`, `:set-min-log-level error`), `-e` to wrap a shell command's output, `-t` for stdin. Prefer over `tail -f | grep` when iterating on filters.
- **ripgrep (`rg`) / fd** — Prefer over `grep`/`find` for code search.
- **yq** — YAML processor (analog of `jq`). Useful for k8s/Argo manifests.

## Environment

This Mac is managed by **nix-darwin** + **home-manager** with declarative Homebrew. Config lives in `~/.config/nix-darwin/`:

- CLI tools → `home.nix` (`home.packages`)
- Brews / casks / system settings → `configuration.nix`
- Dotfiles → `dotfiles/` (symlinked into `$HOME` via `mkOutOfStoreSymlink` — editing source or symlink both work)

When asked to install a tool, add it to the right `.nix` file rather than running `brew install` ad-hoc — the brew list is declarative. After any `.nix` change, the system needs:

```sh
darwin-rebuild switch --flake ~/.config/nix-darwin#default
```

It requires sudo for system activation — ask me to run it, never invoke `sudo` yourself.

LILT repos live under `~/dev/lilt/`, not `~/lilt/`.

## Documentation Output

- Audit/cleanup results: save as markdown in `./docs/` (or repo equivalent) and open in nvim when done
- Multi-step config or migration work: track as a checkbox list in `CLEANUP.md` at the repo root

## Obsidian Knowledge Memory

Claude has a two-layer memory system:
1. **Operational memory** — managed by the harness, auto-loaded each session (prefs, feedback, project context).
2. **Knowledge memory** (Obsidian) — daily journals, evergreen technical notes.

### Vault Path

`/Users/qcharlieshi/Library/Mobile Documents/iCloud~md~obsidian/Documents/Default/`

### How to Read/Write the Vault

The vault is plain markdown on local iCloud. Edit files directly with `Read`, `Edit`, `Write`, and `rg` — no MCP, no CLI wrapper needed. iCloud handles sync to other devices.

- Read a daily note: `Read <vault>/Journal/YYYY-MM-DD.md`
- Append under a heading: `Read` the file, then `Edit` to insert before the next heading
- Search the vault: `rg -i "term" "<vault>"` (scope with `<vault>/Journal/` or `<vault>/Knowledge/`)
- Resolve today's date with Bash: `date +%F`

Use the `obsidian` CLI **only** when you need Obsidian's templating engine — e.g., creating today's daily note from a Templater template that scaffolds frontmatter and sections. For everything else, direct file ops. See `~/.claude/skills/journal/obsidian-cli.md` for the CLI fallback reference.

If you spot an iCloud conflict file (`* (conflicted copy).md`), surface it before continuing — don't silently merge.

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
