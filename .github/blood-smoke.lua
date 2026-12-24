-- Exercise the real first-open parser installation and optional compiler LSP.
local buf = vim.api.nvim_get_current_buf()
local function fail(message)
  io.stderr:write(message, "\n", vim.fn.execute("messages"), "\n")
  vim.cmd.cquit()
end

local function check()
  if vim.bo[buf].filetype ~= "blood" or vim.bo[buf].commentstring ~= "// %s" then
    return fail("Blood filetype or comment settings missing")
  end
  if not vim.treesitter.highlighter.active[buf] then
    return false
  end
  local parser = vim.treesitter.get_parser(buf, "blood")
  if parser:parse()[1]:root():has_error() then
    return fail("Blood sample did not parse")
  end
  if not vim.treesitter.query.get("blood", "highlights") then
    return fail("Blood highlight queries missing")
  end
  if vim.env.WOK_TEST_BLOOD_LSP == "1" then
    local client = vim.lsp.get_clients({ bufnr = buf, name = "blood" })[1]
    if not client then
      return false
    end
    if not client.server_capabilities.hoverProvider or not client.server_capabilities.definitionProvider then
      return fail("Blood server did not advertise hover and definition")
    end
    io.stdout:write("Blood LSP attached at " .. client.root_dir .. "\n")
  end
  io.stdout:write("Blood highlighting ready\n")
  vim.cmd.qall({ bang = true })
  return true
end

local attempts = 0
local function poll()
  local ok, result = pcall(check)
  if not ok then
    return fail(tostring(result))
  end
  if result then
    return
  end
  attempts = attempts + 1
  if attempts >= 1800 then
    return fail("Blood integration did not start")
  end
  vim.defer_fn(poll, 100)
end

vim.schedule(poll)
