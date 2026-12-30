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
