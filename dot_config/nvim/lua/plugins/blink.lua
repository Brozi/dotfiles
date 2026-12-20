return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.fuzzy = opts.fuzzy or {}
      opts.fuzzy.implementation = "prefer_rust_with_warning"
      opts.completion = opts.completion or {}
      opts.completion.menu = vim.tbl_deep_extend("force", opts.completion.menu or {}, {
        draw = {
          columns = {
            { "kind" },
            { "label", "label_description", gap = 1 },
            { "source_name" },
          },
          components = {
            kind = {
              ellipsis = false,
              width = { fill = false }, -- default fills width, which would push label far right
              text = function(ctx)
                return ctx.kind
              end,
              highlight = function(ctx)
                return { { group = ctx.kind_hl, priority = 20000 } }
              end,
            },
            source_name = {
              width = { max = 18 },
              text = function(ctx)
                local client = ctx.item and ctx.item.client_name
                if client == "jupynvim_kernel" then
                  return "[kernel]"
                elseif client then
                  return "[" .. client .. "]"
                end
                return "[" .. ctx.source_name .. "]"
              end,
              highlight = "BlinkCmpSource",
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

      opts.sources = opts.sources or {}
      if type(opts.sources.default) == "table" then
        opts.sources.default = vim.tbl_filter(function(source)
          return source ~= "copilot"
        end, opts.sources.default)
      end

      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        lsp = {
          async = false,
          timeout_ms = 300, -- cuts default 2000ms wait; slower auto-import/kernel items still merge in after
          score_offset = 10,
        },
        snippets = {
          score_offset = -2,
        },
        buffer = {
          score_offset = -5,
          max_items = 5,
        },
      })
    end,
  },
}
