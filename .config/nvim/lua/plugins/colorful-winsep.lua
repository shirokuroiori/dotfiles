return {
  -- アクティブなウィンドウの枠線だけに色を付ける。
  -- nvim の枠線は左と上が隣のウィンドウの持ち物で、ハイライトだけでは四辺を
  -- 塗れないため、枠線の上に細いフロートを重ねるこのプラグインを使う。
  "nvim-zh/colorful-winsep.nvim",
  -- 2026-12 にソースを確認したコミットに固定。
  -- 更新するときは差分を確認してからハッシュを書き換える。
  commit = "7a8664fb8e91bd3435b3128c18dc814b3ddb11f5",
  event = "VeryLazy",
  config = function()
    local winsep = require("colorful-winsep")
    winsep.setup({
      border = "double", -- options.lua の fillchars（二重線）に合わせる
      highlight = require("voltwave.palette").cyan,
      -- ウィンドウが 2 つのときの矢印記号は出さない
      indicator_for_2wins = { position = false },
    })
    -- 遅延読み込みなので、起動時にすでに分割されている場合はここで描画する
    winsep.enable()
  end,
}
