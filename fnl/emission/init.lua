-- NOTE: This file will be copied into lua/ by make.
-- Deprecated alias for ephemeral-diff.nvim, renamed from emission.nvim;
-- removed in v2.0.0.
vim.deprecate(
  "`require('emission')`",
  "`require('ephemeral-diff')` (https://github.com/aileot/ephemeral-diff.nvim)",
  "2.0.0",
  "ephemeral-diff.nvim"
)
return require("ephemeral-diff")
