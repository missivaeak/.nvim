# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## Local debugging

Use `<leader>db` to toggle a breakpoint, `<leader>dc` to launch or continue,
`<leader>du` to toggle the UI, and `<leader>dq` to stop. Use
`:RustLsp debuggables` to select a Rust target in a Cargo project.

LazyVim uses Mason's `js-debug-adapter` and `codelldb`. TypeScript launch
profiles use `tsx` or `ts-node` from PATH. For a Neovim-only fallback, run
`npm install --prefix ~/.local/share/nvim/debug-tools tsx`.

## Local autocomplete

CursorTab suggests code in insert mode. Press Tab to accept, use
`:CursortabToggle` to switch suggestions on or off, and check
`:CursortabStatus` for the plugin's status.

The default setup requests single-line completions from a local model at
`http://127.0.0.1:17861/v1/completions`. Go 1.25+ builds CursorTab. The build
uses `~/.local/share/nvim-local-completion/go/bin/go` if present.

For the Linux user service, put the llama.cpp release (including its libraries)
in `~/.local/share/nvim-local-completion/llama/` and Qwen2.5-Coder 1.5B Base
GGUF in `~/.local/share/nvim-local-completion/qwen.gguf`. This machine uses
the Q8_0 model and CUDA libraries under `/opt/cuda/lib64`. Install the unit with

```sh
install -Dm644 scripts/nvim-completion.service ~/.config/systemd/user/nvim-completion.service
systemctl --user daemon-reload
```

Neovim starts the service on launch. It releases model memory after five idle
minutes. Use `systemctl --user stop nvim-completion` to stop it manually.

A custom dual-model checkout at `~/.local/share/nvim-local-completion/cursortab.nvim`
takes precedence. That setup uses its own inline and Sweep servers on ports
17861 and 17862 and maps Ctrl-N to request the next edit.
