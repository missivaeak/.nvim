-- Run as a minimal Neovim client so filenames are passed over RPC as data.
local filename = assert(arg[1], "Expected a filename")
local line = tonumber(arg[2])
local server = assert(vim.env.NVIM, "No parent Neovim server")
local channel = vim.fn.sockconnect("pipe", server, { rpc = true })
assert(channel > 0, "Could not connect to the parent Neovim")

vim.rpcrequest(channel, "nvim_exec_lua", [[
  local filename, line = ...
  local api = vim.api
  local terminal_buf = api.nvim_get_current_buf()
  local job = vim.bo[terminal_buf].buftype == "terminal"
    and vim.b[terminal_buf].terminal_job_id

  -- Hide LazyGit before opening the file, so its close callback cannot
  -- return focus to the AI pane (or another previously focused window).
  if job then
    if Snacks then
      for _, terminal in pairs(Snacks.terminal.list()) do
        if terminal.buf == terminal_buf then
          terminal:hide()
          break
        end
      end
    end
    vim.fn.chansend(job, "q")
  end

  local function is_editor(win)
    return api.nvim_win_get_config(win).relative == ""
      and vim.bo[api.nvim_win_get_buf(win)].buftype == ""
  end

  local editor = api.nvim_get_current_win()
  if not is_editor(editor) then
    editor = nil
    for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
      if is_editor(win) and (not editor
        or (vim.w[win].sidekick_visit or 0) > (vim.w[editor].sidekick_visit or 0)) then
        editor = win
      end
    end
  end

  vim.cmd.stopinsert()
  if editor then
    api.nvim_set_current_win(editor)
  else
    vim.cmd("belowright new")
  end
  api.nvim_cmd({ cmd = "edit", args = { filename } }, {})
  if line then
    api.nvim_win_set_cursor(0, { math.max(1, math.min(line, api.nvim_buf_line_count(0))), 0 })
  end
  vim.cmd.stopinsert()
  return true
]], { vim.fn.fnamemodify(filename, ":p"), line or false })

vim.fn.chanclose(channel)
