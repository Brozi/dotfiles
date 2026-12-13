return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      basedpyright = {
        settings = {
          basedpyright = {
            disableOrganizeImports = true,
            analysis = {
              typeCheckingMode = "standard",
              diagnosticSeverityOverrides = {
                reportUnusedImport = "none",
                reportUnusedVariable = "none",
                reportUnusedParameter = "none",
                reportDuplicateImport = "none",
                reportWildcardImportFromLibrary = "none",
              },
            },
          },
        },
      },
    },
  },
}
-- mitigate ruff and basedpyright conflicts
