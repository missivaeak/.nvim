local M = {}
local installed = false

-- dap-ui awaits callbacks that nvim-dap can discard when a session closes.
-- Guard only dap-ui's requests, leaving the debugger's own requests unchanged.
function M.setup(opts)
  if installed then
    return
  end
  local timeout_ms = (opts or {}).timeout_ms or 10000
  local create_client = require("dapui.client")
  local proxies = setmetatable({}, { __mode = "k" })

  local function guard(session)
    if not session then
      return nil
    end
    if proxies[session] then
      return proxies[session]
    end
    local pending = {}

    local function request(_, command, args, callback)
      if session.closed then
        callback({ message = "Debug session closed" })
        return
      end
      local completed = false
      local finish
      finish = function(err, response, seq)
        if completed then
          return
        end
        completed = true
        pending[finish] = nil
        if session.closed then
          err, response = { message = "Debug session closed" }, nil
        end
        callback(err, response, seq)
      end
      pending[finish] = true
      local ok, err = pcall(session.request_with_timeout, session, command, args, timeout_ms, finish)
      if not ok then
        finish({ message = tostring(err) })
      end
    end

    session.on_close["dapui_request_guard"] = function()
      local abandoned = pending
      pending = {}
      -- on_close can run in a libuv callback; resume UI coroutines on the main loop.
      vim.schedule(function()
        for finish in pairs(abandoned) do
          finish({ message = "Debug session closed" })
        end
      end)
    end

    local proxy = setmetatable({ request = request }, {
      __index = function(_, key)
        local value = session[key]
        if type(value) == "function" then
          return function(_, ...)
            return value(session, ...)
          end
        end
        return value
      end,
    })
    proxies[session] = proxy
    return proxy
  end

  package.loaded["dapui.client"] = function(session_factory, ...)
    return create_client(function()
      return guard(session_factory())
    end, ...)
  end
  installed = true
end

return M
