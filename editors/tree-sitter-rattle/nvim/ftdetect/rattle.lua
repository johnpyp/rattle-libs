vim.filetype.add({
  extension = {
    rt = "rattle",
    antt = function(path)
      -- The kernel's .core.antt files have their own syntax.
      if not path:match("%.core%.antt$") then return "antt" end
    end,
  },
})
