---
name: nvim-bridge
description: Use when you want to open files in the user's Neovim, stage buffers after research, add files to Harpoon, set marks, drop TrailBlazer trails, generate Kulala HTTP request files, launch scoped grep, run tests via Neotest, or set up debugging sessions with nvim-dap. Use after codebase exploration, feature investigation, test writing, debugging, or any task where the user will navigate code manually next.
---

# Neovim Bridge

Control the user's running Neovim instance via pynvim over a Unix socket.

## Prerequisites

- Neovim launched with `--listen` (user's alias: `vim` maps to `nvim --listen /tmp/nvim-server.pipe`)
- `pynvim` installed (`uv pip install --system --break-system-packages pynvim`)

## Connection

The bridge auto-discovers the socket. Priority:
1. `$NVIM_LISTEN_ADDRESS`
2. `$NVIM` (inside nvim terminal)
3. Sibling tmux pane (parses `--listen` from nvim process args)
4. `/tmp/nvim-server.pipe` (fallback)

**Verify connection before doing anything:**
```bash
python3 ~/.config/nvim/scripts/nvim_bridge.py state
```

If it fails, the user needs to restart nvim with `vim` (their alias) or run `:lua vim.fn.serverstart("/tmp/nvim-server.pipe")` inside nvim.

## Quick Reference

| Command | Usage |
|---------|-------|
| `open <file> [line]` | Open file, optionally jump to line and center |
| `open_many <f1> <f2> ...` | Load multiple buffers, focus first |
| `harpoon_add [file]` | Add current or specified file to Harpoon2 list |
| `harpoon_list` | Show Harpoon entries |
| `mark <A-Z> [file] [line]` | Set global mark at position |
| `trail <file> <line>` | Drop TrailBlazer mark |
| `kulala <file.http>` | Open .http file for Kulala REST client |
| `kulala_gen <out.http> '<json>'` | Generate .http file from JSON spec |
| `scoped_grep <title> <f1> ...` | Launch user's scoped-grep picker on file set |
| `buffers` | List open buffers |
| `cursor` | Get current file, line, col as JSON |
| `state` | Full editor state dump |
| `exec '<lua>'` | Execute arbitrary Lua, return result |
| `cmd '<ex cmd>'` | Execute vim ex command |

**Bridge path:** `~/.config/nvim/scripts/nvim_bridge.py`

All commands: `python3 ~/.config/nvim/scripts/nvim_bridge.py <command> [args...]`

## Workflow: Stage Editor After Research

After investigating a feature or codebase area, stage the user's Neovim so they can explore with their muscle memory:

```bash
BRIDGE="python3 $HOME/.config/nvim/scripts/nvim_bridge.py"

# 1. Open key files
$BRIDGE open_many src/auth/middleware.ts src/auth/token.ts src/auth/types.ts

# 2. Add most important files to Harpoon (user navigates with their Harpoon keymaps)
$BRIDGE harpoon_add src/auth/middleware.ts
$BRIDGE harpoon_add src/auth/token.ts

# 3. Set global marks at the important lines discovered during research
$BRIDGE mark A src/auth/middleware.ts 127   # where tokens are validated
$BRIDGE mark B src/auth/token.ts 42         # where tokens are created

# 4. Drop trail marks for secondary points of interest
$BRIDGE trail src/auth/types.ts 15

# 5. Launch scoped grep so user can search within just these files
$BRIDGE scoped_grep "Auth Investigation" src/auth/middleware.ts src/auth/token.ts src/auth/types.ts
```

## Workflow: Generate Kulala HTTP Requests

After discovering API endpoints, generate an .http file:

```bash
$BRIDGE kulala_gen /tmp/api-investigation.http '[
  {"name": "List users", "method": "GET", "url": "http://localhost:8080/api/users", "headers": {"Authorization": "Bearer {{token}}"}},
  {"name": "Create user", "method": "POST", "url": "http://localhost:8080/api/users", "headers": {"Content-Type": "application/json"}, "body": "{\"name\": \"test\"}"}
]'
```

User then sends requests with `<leader>Rs` in nvim.

## User's Neovim Plugins (Relevant Keymaps)

| Plugin | Key | Action |
|--------|-----|--------|
| Harpoon2 | LazyVim defaults | Navigate harpooned files |
| Recall | `<leader>mm` | Toggle mark |
| Recall | `<leader>ml` | List marks (Snacks picker) |
| TrailBlazer | `<leader>ta` | New trail mark |
| TrailBlazer | `<leader>tb` | Track back |
| TrailBlazer | `<leader>tj/k` | Next/prev trail |
| Kulala | `<leader>Rs` | Send HTTP request |
| Kulala | `<leader>Ra` | Send all requests |
| Scoped Grep | `<C-e>` | Toggle file list / grep in picker |

## Workflow: Run Tests with Neotest

After writing or modifying tests, run them in the user's nvim and show results:

```bash
BRIDGE="python3 $HOME/.config/nvim/scripts/nvim_bridge.py"

# Run the current file's tests
$BRIDGE open src/auth/middleware.test.ts
$BRIDGE exec "require('neotest').run.run(vim.fn.expand('%'))"

# Run a specific test (nearest to cursor) — open file at test line first
$BRIDGE open src/auth/middleware.test.ts 45
$BRIDGE exec "require('neotest').run.run()"

# Run all tests in the project
$BRIDGE exec "require('neotest').run.run(vim.uv.cwd())"

# Re-run the last test (useful after fixing a failure)
$BRIDGE exec "require('neotest').run.run_last()"

# Show test results UI
$BRIDGE exec "require('neotest').summary.toggle()"        # sidebar summary
$BRIDGE exec "require('neotest').output_panel.toggle()"   # output panel at bottom
$BRIDGE exec "require('neotest').output.open({ enter = true, auto_close = true })"  # floating output

# Stop a running test
$BRIDGE exec "require('neotest').run.stop()"

# Watch mode — re-runs on file save
$BRIDGE exec "require('neotest').watch.toggle(vim.fn.expand('%'))"

# Debug nearest test (launches nvim-dap)
$BRIDGE exec "require('neotest').run.run({strategy = 'dap'})"
```

**User's neotest keymaps (LazyVim defaults):**

| Key | Action |
|-----|--------|
| `<leader>tt` | Run file |
| `<leader>tT` | Run all test files |
| `<leader>tr` | Run nearest |
| `<leader>tl` | Run last |
| `<leader>ts` | Toggle summary |
| `<leader>to` | Show output |
| `<leader>tO` | Toggle output panel |
| `<leader>tS` | Stop |
| `<leader>tw` | Toggle watch |
| `<leader>td` | Debug nearest |
| `<leader>ta` | Attach to test |

**Installed adapters:** neotest-python, neotest-golang

## Workflow: Debug with nvim-dap

Stage a debugging session — set breakpoints, configure args, and launch the debugger:

```bash
BRIDGE="python3 $HOME/.config/nvim/scripts/nvim_bridge.py"

# Set breakpoints at lines Claude identified as suspicious
$BRIDGE open src/auth/middleware.ts 127
$BRIDGE exec "require('dap').toggle_breakpoint()"

# Set a conditional breakpoint
$BRIDGE open src/auth/token.ts 42
$BRIDGE exec "require('dap').set_breakpoint('token.expired == true')"

# Set a log point (prints message without stopping)
$BRIDGE exec "require('dap').set_breakpoint(nil, nil, 'token value: ' .. vim.inspect(token))"

# Start/continue the debugger
$BRIDGE exec "require('dap').continue()"

# Step controls
$BRIDGE exec "require('dap').step_over()"
$BRIDGE exec "require('dap').step_into()"
$BRIDGE exec "require('dap').step_out()"
$BRIDGE exec "require('dap').run_to_cursor()"

# Inspect state
$BRIDGE exec "require('dap.ui.widgets').hover()"          # hover value under cursor
$BRIDGE exec "require('dapui').eval()"                     # eval expression
$BRIDGE exec "require('dapui').toggle({})"                 # toggle full DAP UI

# Navigate the call stack
$BRIDGE exec "require('dap').up()"
$BRIDGE exec "require('dap').down()"

# REPL for interactive evaluation
$BRIDGE exec "require('dap').repl.toggle()"

# Stop/terminate the session
$BRIDGE exec "require('dap').terminate()"

# Re-run last debug config
$BRIDGE exec "require('dap').run_last()"
```

### Stage a Full Debug Session

After investigating a bug, set up the debugger so the user can step through:

```bash
BRIDGE="python3 $HOME/.config/nvim/scripts/nvim_bridge.py"

# 1. Open the file and set breakpoints at key locations
$BRIDGE open src/auth/middleware.ts 127
$BRIDGE exec "require('dap').toggle_breakpoint()"
$BRIDGE open src/auth/token.ts 42
$BRIDGE exec "require('dap').set_breakpoint('user.role == nil')"

# 2. Open DAP UI so watches/stack/repl are visible
$BRIDGE exec "require('dapui').toggle({})"

# 3. User starts with <leader>dc (continue) or <leader>td (debug nearest test)
```

### Debug a Test

Combine neotest + dap to debug a specific test:

```bash
# Open the test file at the test function
$BRIDGE open src/auth/middleware.test.ts 45

# Set a breakpoint in the code under test
$BRIDGE open src/auth/middleware.ts 127
$BRIDGE exec "require('dap').toggle_breakpoint()"

# Go back to the test and launch debug mode
$BRIDGE open src/auth/middleware.test.ts 45
$BRIDGE exec "require('neotest').run.run({strategy = 'dap'})"
```

**User's dap keymaps (LazyVim defaults):**

| Key | Action |
|-----|--------|
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Breakpoint condition |
| `<leader>dc` | Continue / Start |
| `<leader>da` | Run with args |
| `<leader>dC` | Run to cursor |
| `<leader>dg` | Go to line (no execute) |
| `<leader>di` | Step into |
| `<leader>do` | Step out |
| `<leader>dO` | Step over |
| `<leader>dP` | Pause |
| `<leader>dl` | Run last |
| `<leader>dt` | Terminate |
| `<leader>dr` | Toggle REPL |
| `<leader>ds` | Session |
| `<leader>du` | Toggle DAP UI |
| `<leader>de` | Eval (normal + visual) |
| `<leader>dw` | Widgets |
| `<leader>dj` | Down (stack) |
| `<leader>dk` | Up (stack) |

**Installed adapters:** nvim-dap-python, nvim-dap-go (via mason-nvim-dap)

## Vim Recipes via `cmd` and `exec`

Most editor staging is just vim commands. Use `cmd` and `exec` instead of adding Python.

### Quickfix List

Populate after finding relevant locations (grep results, errors, TODOs):

```bash
# Populate quickfix from a list of file:line:text entries
$BRIDGE cmd "call setqflist([
  \ {'filename': 'src/auth/middleware.ts', 'lnum': 127, 'text': 'token validation'},
  \ {'filename': 'src/auth/token.ts', 'lnum': 42, 'text': 'token creation'},
  \ {'filename': 'src/auth/types.ts', 'lnum': 15, 'text': 'AuthToken type def'}
  \ ])"
$BRIDGE cmd "copen"

# Or use vimgrep for pattern-based quickfix
$BRIDGE cmd "vimgrep /TODO\\|FIXME\\|HACK/gj src/**/*.ts"
$BRIDGE cmd "copen"
```

User has **nvim-bqf** (better quickfix) and **quicker.nvim** for enhanced navigation.

### Registers

Put a generated regex, snippet, or command into a register for the user to paste/use:

```bash
# Put a regex into register 's' — user pastes with "sp or uses in search with /<C-r>s
$BRIDGE cmd "let @s = '\\v(async\\s+)?function\\s+\\w+Auth'"

# Put a code snippet into register 'c'
$BRIDGE cmd "let @c = 'if (!token.isValid()) { throw new AuthError(); }'"

# Put a shell command into register 'e' — user can run with :@e
$BRIDGE cmd "let @e = '!curl -s localhost:8080/health | jq .'"
```

### Jumplist / Changelist

Navigate to positions to seed the jumplist (user traverses with `<C-o>`/`<C-i>`):

```bash
# Visit locations in order — each becomes a jumplist entry
$BRIDGE cmd "edit src/auth/middleware.ts | 127"
$BRIDGE cmd "edit src/auth/token.ts | 42"
$BRIDGE cmd "edit src/auth/types.ts | 15"
# User now has 3 jumplist entries, navigable with <C-o>/<C-i>
```

### Folds (UFO)

Collapse everything except the area of interest:

```bash
$BRIDGE exec "require('ufo').closeAllFolds()"
# Then open just the fold at the cursor
$BRIDGE cmd "edit src/auth/middleware.ts | 127"
$BRIDGE cmd "normal! zo"
```

### Diff / CodeDiff

Compare two files or code snippets:

```bash
$BRIDGE cmd "edit src/auth/middleware.ts | diffthis"
$BRIDGE cmd "vsplit src/auth/middleware.old.ts | diffthis"

# Or use CodeDiff plugin for snippet comparison
$BRIDGE cmd "CodeDiff"
```

### Octo (GitHub PRs/Issues)

Open a PR or issue directly in nvim:

```bash
$BRIDGE cmd "Octo pr list"
$BRIDGE cmd "Octo issue search assignee:qcharlieshi"
```

### Macros

Record a macro into a register for the user to replay with `@q`:

```bash
# Store a macro that wraps the current line in a try-catch
$BRIDGE cmd "let @q = 'Itry {\\<Esc>A\\<CR>} catch (e) {\\<CR>throw e;\\<CR>}\\<Esc>'"
```

### Seeker (Search)

Launch the user's search pickers:

```bash
$BRIDGE cmd "Seeker grep"         # opens grep picker
$BRIDGE cmd "Seeker git_files"    # opens git file picker
```

### Custom Scoped Grep

Use the user's custom lib for targeted search within specific files:

```bash
$BRIDGE exec "require('lib.scoped-grep').grep_buffers()"           # grep open buffers
$BRIDGE exec "require('lib.scoped-grep').grep_git_changed()"       # grep git changes vs main
```

## Direct pynvim (Escape Hatch)

For complex multi-step operations that need return values between steps:

```bash
python3 -c "
import pynvim
nvim = pynvim.attach('socket', path='/tmp/nvim-server.pipe')
nvim.exec_lua('require(\"some.plugin\").do_thing()', [])
"
```

## Common Mistakes

- **Forgetting to verify connection first** -- always run `state` before a batch of commands
- **Using relative paths** -- the bridge resolves to absolute, but be explicit when the cwd differs between Claude and nvim
- **Sending too many commands without pause** -- pynvim is synchronous per call, but nvim UI needs time to render; batch buffer opens with `open_many` instead of individual `open` calls
- **Adding Python commands for things vim already does** -- use `cmd`/`exec` with vim commands and Lua APIs instead
