return {
  -- ウィンドウに a,s,d,f... のラベルを出して選んだウィンドウへ移動する。
  -- WezTerm の PaneSelect（Ctrl+Shift+P）と同じホームポジションの文字に揃えている。
  -- neo-tree の `w`（open_with_window_picker）でも開き先の選択に使われる。
  "s1n7ax/nvim-window-picker",
  -- 2026-12 にソースを確認したコミットに固定（v2.4.0）。
  -- 更新するときは差分を確認してからハッシュを書き換える。
  commit = "6382540b2ae5de6c793d4aa2e3fe6dbb518505ec",
  -- キー押下時に読み込む。neo-tree からの require でも lazy.nvim が自動で読み込む。
  keys = {
    {
      "<leader>ww",
      function()
        local win = require("window-picker").pick_window()
        if win then
          vim.api.nvim_set_current_win(win)
        end
      end,
      desc = "Pick window",
    },
  },
  opts = {
    -- laststatus = 0 なのでステータスライン表示ではなく中央に大きな文字を出す
    hint = "floating-big-letter",
    selection_chars = "ASDFGHJKL",
    filter_rules = {
      -- 現在のウィンドウもラベル対象に含め、番号がずれないようにする
      include_current_win = true,
      bo = {
        filetype = { "neo-tree", "neo-tree-popup", "notify", "noice" },
        buftype = { "terminal", "quickfix", "prompt" },
      },
    },
  },
}
