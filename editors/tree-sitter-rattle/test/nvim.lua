-- Run in either the staged runtime or the user's normal profile. Use real
-- buffers for filetype/highlighter checks and strings for the rest of the tree.
local root = vim.fs.normalize(vim.fn.getcwd() .. "/../..")

local function check_trees(parser, path)
  parser:parse(true) -- include every injected region
  parser:for_each_tree(function(tree, language)
    assert(not tree:root():has_error(), path .. " has a parse error in " .. language:lang())
  end)
end

local function open(path, language)
  vim.cmd.edit(vim.fn.fnameescape(root .. "/" .. path))
  local buf = vim.api.nvim_get_current_buf()
  assert(vim.bo[buf].filetype == language, path .. " detected as " .. vim.bo[buf].filetype)
  assert(vim.treesitter.highlighter.active[buf], "No active highlighter for " .. path)
  local parser = assert(vim.treesitter.get_parser(buf))
  assert(parser:lang() == language, path .. " loaded " .. parser:lang())
  check_trees(parser, path)
end

local function capture(text, language, name, offset)
  local row, col = unpack(vim.fn.searchpos("\\V\\C" .. text, "cnw"))
  assert(row > 0, "Missing test text: " .. text)
  for _, item in ipairs(vim.treesitter.get_captures_at_pos(0, row - 1, col - 1 + (offset or 0))) do
    if item.lang == language and item.capture == name then return end
  end
  error(("Expected %s @%s on %s"):format(language, name, text))
end

local function test()
  open("examples/formats/src/main.rt", "rattle")
  capture("dialect", "rattle", "attribute")
  capture("Rust", "rattle", "type")
  capture("fn main", "rattle", "keyword.function")
  capture("fn main", "rattle", "function", #"fn ")
  open("lib/serde/src/derive.rt", "rattle")
  capture("derive()", "rattle", "keyword.function")
  capture("$name:ident", "rattle", "variable.parameter")
  capture("stringify!", "rattle", "function.macro")
  open("lib/serde/selection/src/presence.rt", "rattle")
  capture("λ", "antt", "keyword")
  open("lib/regex/progress/src/lib.rt", "rattle")
  capture("ℕ", "antt", "type")
  capture("→", "antt", "operator")
  open("lib/latex/geometry/src/lib.rt", "rattle")
  capture("ensures", "rattle", "keyword")
  capture("result", "antt", "variable.builtin")
  capture("≡", "antt", "operator")
  capture("↔", "antt", "operator")
  open("lib/datetime/calendar/proofs/Calendar.antt", "antt")
  capture("from ", "antt", "keyword")
  capture("≡", "antt", "operator")
  assert(vim.filetype.match({ filename = "example.rs" }) == "rust")
  assert(vim.filetype.match({ filename = "example.core.antt" }) ~= "antt")

  -- Replace a contract in place. Its injection must stay inside the braces
  -- even with a nested comment and a brace in a string.
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "fn check()", "    requires { ⊤ }", "{ done(); }" })
  vim.bo[buf].filetype = "rattle"
  local edited = vim.treesitter.get_parser(buf)
  check_trees(edited, "before edit")
  capture("requires", "rattle", "keyword")
  vim.api.nvim_buf_set_lines(buf, 1, 2, false, {
    '    ensures text { "}" ≡ "}" {- {- } -} -} }',
  })
  check_trees(edited, "after edit")
  capture("text", "rattle", "label")
  capture("≡", "antt", "operator")
  capture("done", "rattle", "function.call")
  vim.api.nvim_buf_delete(buf, { force = true })

  local files = vim.system({
    "git", "-C", root, "ls-files", "-co", "--exclude-standard", "-z", "--", "*.rt", "*.antt",
  }):wait()
  assert(files.code == 0, files.stderr)
  local count = { rattle = 0, antt = 0 }
  for path in files.stdout:gmatch("[^%z]+") do
    local full = root .. "/" .. path
    if vim.uv.fs_stat(full) and not path:match("%.core%.antt$") then
      local lang = path:match("%.rt$") and "rattle" or "antt"
      local input = table.concat(vim.fn.readfile(full, "b"), "\n")
      local parser = vim.treesitter.get_string_parser(input, lang)
      check_trees(parser, path)
      parser:destroy()
      count[lang] = count[lang] + 1
    end
  end
  print(("Neovim OK: filetypes, active highlights, injections, %d .rt and %d .antt files")
    :format(count.rattle, count.antt))
end

local ok, err = xpcall(test, debug.traceback)
if not ok then
  vim.api.nvim_err_writeln(err)
  vim.cmd.cquit(1)
end
