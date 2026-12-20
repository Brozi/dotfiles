return {
  {
    "zbirenbaum/copilot.lua",
    opts = {
      should_attach = function(bufnr, bufname)
        if not vim.bo[bufnr].buflisted then
          return false
        end
        local bt = vim.bo[bufnr].buftype
        if bt == "" then
          return true
        end
        -- jupynvim sets buftype = "acwrite" on .ipynb buffers
        return bt == "acwrite" and bufname:match("%.ipynb$") ~= nil
      end,
      suggestion = {
        enabled = true,
        auto_trigger = true,
        hide_during_completion = true, -- set false to see ghost text while popup is open
        keymap = {
          accept = false, -- handled by LazyVim's <Tab> ai_accept action
          accept_word = "<M-w>",
          accept_line = "<M-l>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
      panel = { enabled = false },
    },
  },
  -- ensure Copilot never gets pulled into blink.cmp popup
  {
    "fang2hou/blink-copilot",
    enabled = false,
  },
}
