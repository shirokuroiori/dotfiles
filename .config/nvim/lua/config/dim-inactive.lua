-- 非アクティブなウィンドウの文字色を背景色に寄せて暗くする。
-- 背景には触らないので voltwave の transparent と両立する。
-- ペイン単位の減光は WezTerm 側の inactive_pane_hsb が担当する。
local BACKGROUND = 0x200933 -- wezterm/colors/voltwave.toml の background と揃える
local KEEP = 0.5 -- 元の文字色を残す割合（小さいほど暗い）

local ns = vim.api.nvim_create_namespace("dim_inactive")

local function blend(color)
  local result = 0
  for _, shift in ipairs({ 65536, 256, 1 }) do
    local fg = math.floor(color / shift) % 256
    local bg = math.floor(BACKGROUND / shift) % 256
    result = result + math.floor(fg * KEEP + bg * (1 - KEEP)) * shift
  end
  return result
end

-- 現在の全ハイライトから「暗い版」を作る
local function build()
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    -- 枠線は左と上が隣のウィンドウの持ち物なので、暗くすると濃さにムラが出る
    if hl.fg and name ~= "WinSeparator" then
      hl.fg = blend(hl.fg)
      vim.api.nvim_set_hl(ns, name, hl)
    end
  end
end

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function apply()
  local current = vim.api.nvim_get_current_win()
  -- Telescope などのフロートを開いている間は元の見た目を保つ
  if is_float(current) then
    return
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local dimmed = vim.api.nvim_get_hl_ns({ winid = win }) == ns
    -- winhighlight を持つウィンドウ（neo-tree など）は配色が衝突するので対象外
    local dim = win ~= current and not is_float(win) and vim.wo[win].winhighlight == ""
    if dim and not dimmed then
      vim.api.nvim_win_set_hl_ns(win, ns)
    elseif dimmed and not dim then
      vim.api.nvim_win_set_hl_ns(win, 0)
    end
  end
end

local group = vim.api.nvim_create_augroup("dim_inactive", { clear = true })

vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter", "TabEnter" }, {
  group = group,
  callback = vim.schedule_wrap(apply),
})

-- 配色の変更時と、遅延読み込みのプラグインが色を追加した後に作り直す
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = vim.schedule_wrap(build) })
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = { "VeryLazy", "LazyLoad" },
  callback = vim.schedule_wrap(build),
})

build()
