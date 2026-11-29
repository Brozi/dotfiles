return {
  {
    "vhyrro/luarocks.nvim",
    priority = 1000,
    lazy = false,
    init = function()
      package.path = package.path
        .. ";"
        .. vim.fn.stdpath("data")
        .. "/lazy/luarocks.nvim/.rocks/share/lua/5.1/luarocks/vendor/?.lua"
    end,
    opts = {
      rocks = { "luautf8" },
    },
  },
  {
    "chrisgrieser/nvim-spider",
    dependencies = { "vhyrro/luarocks.nvim" },
    opts = {
      skipInsignificantPunctuation = false,
      subwordMovement = true,
      consistentOperatorPending = false,
    },
    keys = {
      {
        "w",
        "<cmd>lua require('spider').motion('w')<CR>",
        mode = { "n", "o", "x" },
        desc = "Move to start of the next word",
      },
      {
        "e",
        "<cmd>lua require('spider').motion('e')<CR>",
        mode = { "n", "o", "x" },
        desc = "Move to the end of the word",
      },
      {
        "b",
        "<cmd>lua require('spider').motion('b')<CR>",
        mode = { "n", "o", "x" },
        desc = "Move to the start of the previous word",
      },
    },
  },
}
