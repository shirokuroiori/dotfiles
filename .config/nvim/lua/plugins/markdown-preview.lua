-- return {}
return {
  "iamcco/markdown-preview.nvim",
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  -- 上流の yarn.lock は v1 形式。yarn 4 だと変換されて固定が効かないため yarn 1 系を使う
  build = "cd app && npx --yes yarn@1.22.22 install --frozen-lockfile --ignore-scripts",
  init = function()
    vim.g.mkdp_filetypes = { "markdown" }
  end,
  ft = { "markdown" },
}

