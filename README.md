# 99
A Neovim AI client configured for my personal taste and workflow needs.

Forked from the original project to suit my development style and AI integration preferences.

## About
This is a personal fork of 99, tailored for my day-to-day Neovim workflow. The core functionality remains the same, but configuration and usage patterns reflect my personal preferences for how AI assistance should integrate with text editing.

I believe that hand coding combined with thoughtful AI assistance creates the best development experience, and this fork embodies that philosophy for my use case.

## Saved Prompts
You can save and reuse prompts across sessions. Prompts are stored in `data/99/prompts.json` and managed automatically.

### Pick a saved prompt
Use `<leader>9p` (or call `_99.pick_saved_prompt()`) to browse and select from your saved prompts. This will present a picker with all saved prompts and run the selected one via `_99.visual()`.

```lua
-- Manually trigger the picker
_99.pick_saved_prompt()
```

### Delete a saved prompt
Use `_99.delete_saved_prompt()` to remove a specific saved prompt from the list.

### Auto-save prompts
Prompts are automatically saved after successful requests via the `auto_save_prompts` option (default: `true`). You can disable this with:

```lua
_99.setup({
    auto_save_prompts = false,
})
```

## Quick Start
```lua
{
    "AGutierrezR/99",
    config = function()
        local _99 = require("99")
        _99.setup({
            -- Personal provider and model preferences
            provider = _99.Providers.OpenCodeProvider,
            model = "opencode/beam-free", -- run `opencode models` to see list
            -- ...
        })
    end,
}
```

## Core Concepts
99 is an agentic workflow that melds the current programmer's ability with the amazing powers of LLMs. Instead of being a replacement, it's meant to augment the programmer.

The direction of 99 progresses into agentic programming and surfacing of information. Through `search` and `work`, you can find and fix code, debug tests, and manage development tasks.

### Basic Setup
```lua
{
    "ThePrimeagen/99",
    config = function()
        local _99 = require("99")

        local cwd = vim.uv.cwd()
        local basename = vim.fs.basename(cwd)
        _99.setup({
            logger = {
                level = _99.DEBUG,
                path = "/tmp/" .. basename .. ".99.debug",
                print_on_error = true,
            },
            tmp_dir = "./tmp",

            completion = {
                source = "cmp" | "blink",
            },

            md_files = {
                "AGENT.md",
            },
        })

        -- Visual mode selection
        vim.keymap.set("v", "<leader>9v", function()
            _99.visual()
        end)

        -- Cancel in-flight requests
        vim.keymap.set("n", "<leader>9x", function()
            _99.stop_all_requests()
        end)

        -- Search
        vim.keymap.set("n", "<leader>9s", function()
            _99.search()
        end)
    end,
}
```

## Usage
I highly recommend trying out `search` as it's the direction the library is going.

```lua
_99.search()
```

### Available Commands
| Name | Description |
|---|---|
| `setup` | Sets up 99. Must be called for this library to work. Configures in-flight request spinners, default values, and completion. |
| `search` | Performs a search across your project with the prompt you provide and returns locations with notes for your quick fix list. |
| `vibe` | Asks the AI provider to perform a vibe session. |
| `open` | Opens a selection window to display last interaction contents. For search and vibe, opens the qfix window. |
| `visual` | Takes your current selection and sends it along with a prompt, replacing your visual selection with results. |
| `view_logs` | View logs from previous requests. |
| `stop_all_requests` | Stops all in-flight requests (kills the underlying process). |
| `clear_previous_requests` | Clears all previous search and visual operations. |
| `pick_saved_prompt` | Pick a saved prompt from the prompt list and run it via visual mode. Presents a picker with all saved prompts. |
| `delete_saved_prompt` | Delete a specific saved prompt from the saved prompts list. |

## API

### setup
Sets up 99. Must be called for this library to work. This is how we set up in-flight request spinners, set default values, get completion to work the way you want it to.

```lua
_99.setup({
    provider = _99.Providers.OpenCodeProvider,
    model = "sonnet-4",
    logger = {
        level = _99.DEBUG,
        path = "/tmp/99.debug",
    },
    auto_save_prompts = true,
})
```

### search
Performs a search across your project with the prompt you provide and returns out a list of locations with notes that will be put into your quick fix list.

### vibe
Asks the AI provider currently being used to perform a vibe session.

### open
Opens a selection window for you to select the last interaction to open and display its contents in a way that makes sense for its type.

### visual
Takes your current selection and sends that along with the prompt provided and replaces your visual selection with the results.

### view_logs
View logs allows you to select the request you want to see and then you get to see the logs.

### stop_all_requests
Stops all in-flight requests. This means the underlying process will be killed (OpenCode) and any result will be discarded.

### clear_previous_requests
Clears all previous search and visual operations.

### Extensions
Check out Worker for a cool abstraction on search and vibe. Until it takes into worktree territory and you can swap between setups super slick, it is going to be a single bit of work that you can provide the description and then use search to find what is left that needs to be done.

## _99.Extensions.Worker
A persistent way to keep track of work. This will likely be where the most change and focus goes into. I would like to take this into worktree territory and be able to swap between stuff super slick.

Until then, it is going to be a single bit of work that you can provide the description and then use search to find what is left that needs to be done.

### set_work
Will set the work for the project. If opts provide a description then no input capture of work description will be required.

### search
Will use _99.search to find what is left to be done for this work item to be considered done.

## _99.Options
Configuration options for 99.

| Name | Type | Default Value | Description |
|---|---|---|---|
| `logger` | `_99.Logger.Options \| nil` | - | Logger configuration |
| `model` | `string \| nil` | - | AI model to use |
| `in_flight_options` | `_99.StatusWindow.Opts \| nil` | - | Status window options |
| `md_files` | `string[] \| nil` | - | Markdown files to auto-add based on location |
| `provider` | `_99.Providers.BaseProvider \| nil` | - | AI provider to use |
| `provider_extra_args` | `string[] \| nil` | - | Extra arguments for the provider |
| `display_errors` | `boolean \| nil` | - | Display errors in UI |
| `auto_add_skills` | `boolean \| nil` | - | Automatically add skills |
| `completion` | `_99.Completion \| nil` | - | Completion source configuration |
| `tmp_dir` | `string \| nil` | - | Temporary directory for operations |
| `prompts` | `table \| nil` | - | Override prompt templates merged over defaults |
| `max_retries` | `number \| nil` | 1 | Number of automatic retries when output is invalid/empty |
| `validate_output` | `function \| nil` | - | Custom validation function for retry logic |
| `auto_save_prompts` | `boolean \| nil` | `true` | Automatically save successful user prompts to `prompts_file` |
| `prompts_file` | `string \| nil` | `data/99/prompts.json` | Path to JSON file storing saved prompts |

## Providers
99 supports multiple AI CLI backends. Set `provider` in your setup to switch. If you don't set `model`, the provider's default is used.

| Provider | CLI tool | Default model |
|---|---|---|
| `OpenCodeProvider` (default) | `opencode` | `opencode/claude-sonnet-4-5` |
| `ClaudeCodeProvider` | `claude` | `claude-sonnet-4-5` |
| `CopilotProvider` | `copilot` | `github-copilot/claude-sonnet-5` |
| `CursorAgentProvider` | `cursor-agent` | `sonnet-4.5` |
| `KiroProvider` | `kiro-cli` | `claude-sonnet-4.5` |
| `GeminiCLIProvider` | `gemini` | `auto` |
| `PiProvider` | `pi` | `anthropic/claude-sonnet-4-5` |

```lua
_99.setup({
    provider = _99.Providers.ClaudeCodeProvider,
    model = "claude-sonnet-4-5",
})
```

## Extensions

### Telescope Model Selector
If you have [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) installed, you can switch models on the fly via the Telescope picker:

```lua
vim.keymap.set("n", "<leader>9m", function()
  require("99.extensions.telescope").select_model()
end)
```

The selected model is used for all subsequent requests in the current session.

### Telescope Provider Selector
Switch between providers (OpenCode, Claude, Cursor, Kiro) without restarting Neovim. Switching provider also resets the model to that provider's default.

```lua
vim.keymap.set("n", "<leader>9p", function()
  require("99.extensions.telescope").select_provider()
end)
```

### fzf-lua
If you use [fzf-lua](https://github.com/ibhagwan/fzf-lua) instead of telescope, the same pickers are available:

```lua
vim.keymap.set("n", "<leader>9m", function()
  require("99.extensions.fzf_lua").select_model()
end)

vim.keymap.set("n", "<leader>9p", function()
  require("99.extensions.fzf_lua").select_provider()
end)
```

### snacks.nvim
If you use [snacks.nvim](https://github.com/folke/snacks.nvim) instead of telescope or fzf-lua, the same pickers are available:

```lua
vim.keymap.set("n", "<leader>9m", function()
  require("99.extensions.snacks").select_model()
end)

vim.keymap.set("n", "<leader>9p", function()
  require("99.extensions.snacks").select_provider()
end)
```
```

## Reporting a bug
To report a bug, please provide the full running debug logs. This may require a bit of back and forth.

Please do not request features. We will hold a public discussion on Twitch about features, which will be a much better jumping point than a bunch of requests that I have to close down. If you do make a feature request, I'll just shut it down instantly.

### The logs
To get the last run's logs execute `:lua require("99").view_logs()`.

### Don't forget
If there are secrets or other information in the logs you want to be removed, make sure to delete the `query` printing. This will likely contain information you may not want to share.