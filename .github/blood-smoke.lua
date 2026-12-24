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
  -- The sample has a multiline greet function (lines 3–5). Test the
  -- actual window folding, not just presence of the fold expression.
  if vim.fn.foldlevel(4) <= 0 then
    return fail("Blood function has no fold")
  end
  vim.api.nvim_win_set_cursor(0, { 4, 0 })
  vim.cmd("normal! zc")
  if vim.fn.foldclosed(4) < 0 then
    return fail("Blood function fold could not close")
  end
  vim.cmd("normal! zo")

  if vim.env.WOK_TEST_BLOOD_LSP == "1" then
    local client = vim.lsp.get_clients({ bufnr = buf, name = "blood" })[1]
    if not client then
      return false
    end
    if not client.server_capabilities.hoverProvider or not client.server_capabilities.definitionProvider then
      return fail("Blood server did not advertise hover and definition")
    end
    local root = vim.fs.root(buf, "workspace.blood") or vim.fs.root(buf, "package.blood")
    if not root or client.root_dir ~= root then
      return fail("Blood server did not attach to a manifest root")
    end
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local col = assert(lines[3]:find("greet", 1, true))
    local hover = client:request_sync("textDocument/hover", {
      textDocument = { uri = vim.uri_from_bufnr(buf) },
      position = { line = 2, character = col - 1 },
    }, 15000, buf)
    if not hover or hover.err or not hover.result or hover.result == vim.NIL then
      return fail("Blood server did not return hover for greet")
    end
    io.stdout:write("Blood LSP returned hover at " .. client.root_dir .. "\n")
  end
  io.stdout:write("Blood highlighting and folding ready\n")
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
