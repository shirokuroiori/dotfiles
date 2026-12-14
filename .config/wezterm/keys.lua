local wezterm = require 'wezterm'

-- smart-splits.nvim 以外のキーバインドはここに置く。
-- Ctrl+hjkl（移動）/ Alt+hjkl（リサイズ）は wezterm.lua 側で
-- smart-splits の wezterm plugin に委譲している。
return {
  -- ペインのズームトグル（全画面↔分割）
  {
    key = 'z',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.TogglePaneZoomState,
  },

  -- 分割（"\" = 縦棒で横方向に分割、"-" で縦方向に分割）
  -- phys: 指定でキーボードレイアウト/kitty_keyboard プロトコルの揺れを回避
  {
    key = 'phys:Backslash',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' },
  },
  {
    key = 'phys:Minus',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
  },

  -- 現在ペインを閉じる
  {
    key = 'w',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.CloseCurrentPane { confirm = true },
  },

  -- ペインの並び替え（時計回り / 反時計回り）
  -- 反時計回りは Ctrl+Alt+Shift+r（mods に SHIFT を入れる時は key を小文字のままにする）
  {
    key = 'r',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.RotatePanes 'Clockwise',
  },
  {
    key = 'r',
    mods = 'CTRL|ALT|SHIFT',
    action = wezterm.action.RotatePanes 'CounterClockwise',
  },

  -- 番号オーバーレイで選んだペインと現在ペインをスワップ
  {
    key = 's',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.PaneSelect { mode = 'SwapWithActive' },
  },

  -- 番号オーバーレイで選んだペインにフォーカスをワープ
  {
    key = 'p',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.PaneSelect { mode = 'Activate' },
  },

  -- エージェント一覧（Cmd+Shift+A）は wezterm-agents プラグインの
  -- apply_to_config（dashboard_key）が config.keys に追記する。

  -- workspace一覧をfuzzy検索で表示（docs/wezterm-ai-agent-ideas.md §6）。
  -- 選ぶとそのworkspaceに属するWindow群だけが手前に表示される。
  {
    key = 'p',
    mods = 'CMD|SHIFT',
    action = wezterm.action.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' },
  },

  -- コピーモード（デフォルトは選択モードが残ったまま入るため、
  -- 入った直後に ClearSelectionMode して「選択なしで閲覧」から始める）
  -- v: 文字選択 / V: 行選択 / y: コピーして抜ける / q, Esc: 抜ける
  {
    key = 'x',
    mods = 'CTRL|SHIFT',
    action = wezterm.action.Multiple {
      wezterm.action.ActivateCopyMode,
      wezterm.action.CopyMode 'ClearPattern',
      wezterm.action.CopyMode 'ClearSelectionMode',
    },
  },

  -- 表示中の画面を右分割の nvim で開いてコピーする（Claude Code の出力の引用など）。
  -- 見えている範囲（viewport_rows）だけを渡す。折り返しは logical lines で 1 行に戻す。
  -- この nvim は y がそのままクリップボードに入り、:q でペインごと閉じる。
  -- GUI 起動の WezTerm は PATH を引き継がないことがあるので nvim は絶対パス
  -- （nvim 内から呼ばれるコマンド用に下で PATH も補っている）。
  {
    key = 'y',
    mods = 'CTRL|SHIFT',
    action = wezterm.action_callback(function(window, pane)
      local dims = pane:get_dimensions()
      local text = pane:get_logical_lines_as_text(dims.viewport_rows)

      local path = os.tmpname()
      local f = io.open(path, 'w')
      if not f then
        return
      end
      f:write(text)
      f:close()

      window:perform_action(wezterm.action.SplitPane {
        direction = 'Right',
        command = {
          args = {
            '/opt/homebrew/bin/nvim',
            '-c', 'normal! G',
            '-c', 'setlocal buftype=nofile',
            '-c', 'set clipboard=unnamedplus',
            -- 読み込み後すぐに一時ファイルを消す（buffer は残るので操作に支障なし）
            '-c', 'call delete(expand("%"))',
            path,
          },
          -- シェルを経由しないため PATH が GUI の最小構成になる。im-select など
          -- nvim プラグインが呼ぶ Homebrew のコマンドが見つかるよう補う。
          set_environment_variables = {
            PATH = '/opt/homebrew/bin:' .. (os.getenv 'PATH' or '/usr/bin:/bin'),
          },
        },
      }, pane)
    end),
  },
}