return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      local function is_cmdline()
        return vim.api.nvim_get_mode().mode == "c" or vim.fn.win_gettype() == "command"
      end

      opts.fuzzy = opts.fuzzy or {}
      opts.fuzzy.implementation = "prefer_rust_with_warning"
      opts.completion = opts.completion or {}
      opts.completion.menu = vim.tbl_deep_extend("force", opts.completion.menu or {}, {
        draw = {
          columns = {
            { "label" },
            { "kind", "signature", gap = 1 },
            { "label_description" },
          },
          components = {
            label = {
              width = { fill = false, max = 35 },
              text = function(ctx)
                -- keep label_detail attached to label in cmdline; show it after kind otherwise
                return ctx.label .. (is_cmdline() and ctx.label_detail or "")
              end,
            },
            kind = {
              ellipsis = false,
              width = { fill = false }, -- default fills width, which would push label far right
              text = function(ctx)
                return " " .. ctx.kind -- extra breathing room without changing cmdline gap
              end,
              highlight = function(ctx)
                return { { group = ctx.kind_hl, priority = 20000 } }
              end,
            },
            signature = {
              width = { max = 45 },
              text = function(ctx)
                local text = ctx.label_detail
                if text == "" and ctx.item and type(ctx.item.detail) == "string" then
                  text = ctx.item.detail:gsub("\n", " ")
                end
                return text
              end,
              highlight = "BlinkCmpLabelDetail",
            },
            label_description = {
              width = { max = 25 },
              text = function(ctx)
                return ctx.label_description
              end,
              highlight = "Type",
            },
          },
        },
      })
      opts.completion.documentation = vim.tbl_deep_extend("force", opts.completion.documentation or {}, {
        auto_show = true,
        auto_show_delay_ms = 200,
      })
      opts.completion.trigger = vim.tbl_deep_extend("force", opts.completion.trigger or {}, {
        show_on_blocked_trigger_characters = { " ", "\n", "\t", "'", '"', "(", "[", "/" },
      })
      -- keep default icons and layout in command-line completion
      opts.cmdline = vim.tbl_deep_extend("force", opts.cmdline or {}, {
        completion = {
          menu = {
            draw = {
              columns = { { "kind_icon" }, { "label", "label_description", gap = 1 } },
            },
          },
        },
      })

      opts.sources = opts.sources or {}
      if type(opts.sources.default) == "table" then
        opts.sources.default = vim.tbl_filter(function(source)
          return source ~= "copilot"
        end, opts.sources.default)
      end

      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        lsp = {
          async = false,
          timeout_ms = 1200, -- cuts default 2000ms wait; slower auto-import/kernel items still merge in after
          score_offset = 10,
        },
        snippets = {
          score_offset = -2,
        },
        buffer = {
          enabled = function()
            return vim.bo.filetype ~= "python"
          end,
          score_offset = -5,
          max_items = 5,
        },
      })
    end,
  },
}
