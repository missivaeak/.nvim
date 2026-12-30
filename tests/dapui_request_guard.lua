-- Run with: nvim --headless -u NONE -i NONE -l <this-file>
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(root)
for _, plugin in ipairs({ "nvim-dap", "nvim-dap-ui", "nvim-nio" }) do
  vim.opt.runtimepath:append(vim.fn.stdpath("data") .. "/lazy/" .. plugin)
end
local dap = require("dap")
local nio = require("nio")
local util = require("dapui.util")
local Session = require("dap.session")
require("dapui.config").setup({})

local active
local next_id = 0
local function session(auto_reply)
  next_id = next_id + 1
  local s = {
    id = next_id,
    seq = 1,
    closed = false,
    on_close = {},
    calls = {},
    current_frame = { id = next_id },
    auto_reply = auto_reply,
    request_with_timeout = Session.request_with_timeout,
  }
  function s:request(command, args, callback)
    local seq = self.seq
    self.seq = seq + 1
    local call = { command = command, args = args, callback = callback, seq = seq }
    self.calls[#self.calls + 1] = call
    if self.auto_reply then
      vim.defer_fn(function()
        self:reply(call, { variables = { { name = "answer", value = "42", variablesReference = 0 } } })
      end, 1)
    end
  end
  function s:reply(call, body)
    for _, listener in pairs(dap.listeners.before[call.command]) do
      listener(self, nil, body, call.args, call.seq)
    end
    call.callback(nil, body, call.seq)
    for _, listener in pairs(dap.listeners.after[call.command]) do
      listener(self, nil, body, call.args, call.seq)
    end
  end
  function s:close()
    self.closed = true
    for _, callback in pairs(self.on_close) do
      callback(self)
    end
    self.on_close = {}
    -- Model the adapter disappearing without replying to pending requests.
  end
  function s:_frame_set(frame)
    self.current_frame = frame
  end
  return s
end

local function wait_for(predicate, message)
  assert(vim.wait(500, predicate, 5), message)
end
local function scopes_response(s)
  local response = { scopes = { { name = "Local", variablesReference = 1, expensive = false } } }
  for _, listener in pairs(dap.listeners.after.scopes) do
    listener(s, nil, response, { frameId = s.current_frame.id }, s.seq)
  end
end
local function create_scopes()
  local client = require("dapui.client")(function()
    return active
  end)
  local element = require("dapui.elements.scopes")(client)
  return client, element
end
local function populated(element)
  return table.concat(vim.api.nvim_buf_get_lines(element.buffer(), 0, -1, false), "\n"):find("answer = 42", 1, true)
end
local function cleanup(client, element)
  client.shutdown()
  util.stop_render_tasks()
  vim.api.nvim_buf_delete(element.buffer(), { force = true })
end

-- First demonstrate the actual installed renderer getting stuck without the guard.
local old = session(false)
active = old
local client, element = create_scopes()
scopes_response(old)
wait_for(function()
  return #old.calls == 1
end, "Initial request was not sent")
old:close()
active = session(true)
scopes_response(active)
vim.wait(80, function()
  return false
end, 5)
assert(#active.calls == 0 and not populated(element), "Baseline did not reproduce the stuck renderer")
cleanup(client, element)
print("PASS: reproduced the original blank Scopes pane")

require("config.dapui_request_guard").setup({ timeout_ms = 40 })
local factory = require("dapui.client")
require("config.dapui_request_guard").setup()
assert(require("dapui.client") == factory, "Repeated setup installed the guard twice")

old = session(false)
active = old
client, element = create_scopes()
scopes_response(old)
wait_for(function()
  return #old.calls == 1
end, "Guarded request was not sent")
old:close()
active = session(true)
scopes_response(active)
wait_for(function()
  return populated(element)
end, "New session did not render after old session closed")
assert(active.calls[1].command == "variables")
cleanup(client, element)
print("PASS: closing a session mid-request allows the next session to render")

active = session(false)
client, element = create_scopes()
scopes_response(active)
wait_for(function()
  return #active.calls == 1
end, "Timeout request was not sent")
active.auto_reply = true
scopes_response(active)
wait_for(function()
  return populated(element)
end, "Renderer remained blocked after timeout")
cleanup(client, element)
print("PASS: an unanswered request times out and the renderer recovers")

-- A late response after cancellation must not resume an already completed coroutine.
active = session(false)
client = require("dapui.client")(function()
  return active
end)
local completions, result_ok = 0, nil
nio.run(function()
  result_ok = pcall(client.request.variables, { variablesReference = 1 })
  completions = completions + 1
end)
wait_for(function()
  return #active.calls == 1
end, "Cancellation request was not sent")
local cancelled = active
cancelled:close()
wait_for(function()
  return completions == 1
end, "Close did not cancel the UI request")
assert(not result_ok, "Closed session request was reported as successful")
cancelled:reply(cancelled.calls[1], { variables = {} })
vim.wait(60, function()
  return false
end, 5)
assert(completions == 1, "Late response completed a cancelled request twice")
client.shutdown()
print("PASS: late responses cannot complete cancelled requests twice")

active = session(true)
client = require("dapui.client")(function()
  return active
end)
local frame = { id = 99 }
client.session._frame_set(frame)
assert(active.current_frame == frame, "Session methods modified the proxy instead of the real session")
local completed = false
nio.run(function()
  assert(client.request.variables({ variablesReference = 1 }).variables[1].value == "42")
  completed = true
end)
wait_for(function()
  return completed
end, "Normal request failed")
active:close()
client.shutdown()
print("PASS: normal values and selecting stack frames still work")
print("All DAP UI request guard checks passed")
