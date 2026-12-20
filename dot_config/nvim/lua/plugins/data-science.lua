return {
  {
    "sheng-tse/jupynvim",
    lazy = false,
    build = function(plugin)
      local install = loadfile(plugin.dir .. "/lua/jupynvim/install.lua")()
      install.run(plugin)
    end,
    opts = {
      log_level = "info",
      max_output_lines = 200,
      image_rows = 25,
      -- Keep jupynvim's default key suffixes, but move <leader>n* to <leader>j*
      -- so it doesn't collide with LazyVim's <leader>n notification history.
      keymaps = {
        run_advance_alt = "<leader>jr",
        run_all = "<leader>jR",
        run_above = "<leader>jA",
        run_below = "<leader>jB",
        add_above = "<leader>ja",
        add_below = "<leader>jb",
        enter_output_dn = "<leader>je",
        enter_output_up = "<leader>jE",
        delete_cell = "<leader>jd",
        move_up = "<leader>jk",
        move_down = "<leader>jj",
        to_markdown = "<leader>jm",
        to_code = "<leader>jy",
        pick_kernel = "<leader>jK",
        start_kernel = "<leader>js",
        stop_kernel = "<leader>jS",
        interrupt_kernel = "<leader>ji",
        restart_kernel = "<leader>jx",
        expand_output = "<leader>jo",
        hide_output = "<leader>jO",
        limit_output = "<leader>jl",
        clear_output = "<leader>jc",
        clear_all = "<leader>jC",
        save_image = "<leader>jI",
        delete_image = "<leader>jD",
        refresh = "<leader>jL",
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      opts.spec = opts.spec or {}
      table.insert(opts.spec, {
        {
          "<leader>j",
          group = "jupyter",
          mode = "n",
          cond = function()
            return vim.fn.expand("%:e") == "ipynb"
          end,
        },
      })
    end,
  },
}
