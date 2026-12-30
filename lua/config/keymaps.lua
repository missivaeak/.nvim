-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set
map("i", "jj", "<Esc>", { noremap = false })
map("i", "<Home>", "<C-o>^")
map("n", "<Home>", "^")
local function jump_error(direction)
  vim.diagnostic.jump({
    count = direction * vim.v.count1,
    severity = vim.diagnostic.severity.ERROR,
  })
end
map("n", "<C-e>", function() jump_error(1) end, { desc = "Next Error" })
map("n", "<C-o>", function() jump_error(-1) end, { desc = "Previous Error" })
local function close_project_buffers(root)
  root = vim.fs.normalize(root)
  local prefix = root == "/" and root or root .. "/"
  local modified = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "" then
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= "" then
        local path = vim.fs.normalize(name)
        if path == root or path:sub(1, #prefix) == prefix then
          local displayed = false
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == buf then
              displayed = true
              break
            end
          end
          if not displayed then
            if vim.bo[buf].modified then
              modified = modified + 1
            else
              pcall(vim.api.nvim_buf_delete, buf, { force = false })
            end
          end
        end
      end
    end
  end
  if modified > 0 then
    vim.notify(("Kept %d modified buffer(s) from the previous project"):format(modified), vim.log.levels.WARN)
  end
end
map("n", "<leader>fp", function()
  local previous_root = LazyVim.root()
  Snacks.picker.projects({
    confirm = function(picker, item)
      picker:close()
      if not item then
        return
      end
      -- Save before closing the tab or deleting its buffers.
      local persistence = require("persistence")
      if persistence.active() then
        persistence.save()
      end
      local previous_tab = vim.api.nvim_get_current_tabpage()
      vim.cmd.tabnew()
      vim.cmd.tcd(vim.fn.fnameescape(item.file))
      vim.cmd.tabclose(tostring(vim.api.nvim_tabpage_get_number(previous_tab)))
      close_project_buffers(previous_root)
      Snacks.picker.actions.load_session({ close = function() end }, item)
    end,
  })
end, { desc = "Projects (new tab)" })
local function open_quarter_height_terminal(cwd)
  local terminal, created = Snacks.terminal.get(nil, {
    cwd = cwd,
    win = { position = "bottom", height = 0.25 },
  })
  if not created then
    terminal.opts.position = "bottom"
    terminal.opts.height = 0.25
    terminal:toggle()
  end
  if terminal:win_valid() then
    vim.api.nvim_win_set_height(terminal.win, math.floor(vim.o.lines * 0.25))
  end
end
map("n", "<leader>ft", function() open_quarter_height_terminal(LazyVim.root()) end, { desc = "Terminal (root, quarter height)" })
map("n", "<Leader>e", function()
  local MiniFiles = require("mini.files")
  local buffer_name = vim.api.nvim_buf_get_name(0)
  local in_starter = buffer_name:find("ministarter") ~= nil

  if in_starter then
    MiniFiles.open()
    MiniFiles.reveal_cwd()
    return
  end

  local _ = MiniFiles.close() or MiniFiles.open(buffer_name, false)
  vim.schedule(MiniFiles.reveal_cwd)
end, { desc = "Explore files" })

-- DAP
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "Toggle breakpoint" })
map("n", "<leader>dc", function() require("dap").continue() end, { desc = "Continue" })
map("n", "<leader>di", function() require("dap").step_into() end, { desc = "Step into" })
map("n", "<leader>do", function() require("dap").step_over() end, { desc = "Step over" })
map("n", "<leader>dO", function() require("dap").step_out() end, { desc = "Step out" })
map("n", "<leader>dq", function() require("dap").terminate() end, { desc = "Terminate" })
map("n", "<leader>du", function() require("dapui").toggle() end, { desc = "Toggle DAP UI" })
map("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
