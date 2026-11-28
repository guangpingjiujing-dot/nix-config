{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;

    # $EDITOR, $VISUAL 環境変数を nvim に設定する
    defaultEditor = true;

    # RubyとPython3のサポートは不要なため無効化する（home-manager 26.05以降のデフォルト）
    withRuby = false;
    withPython3 = false;

    # Nix が管理するのは「どのプラグインを入れるか」だけ
    # 「プラグインをどう設定するか」は nvim/ 配下の Lua ファイルで管理する
    plugins = with pkgs.vimPlugins; [
      nvim-cmp           # 補完エンジン
      cmp-nvim-lsp       # LSP を補完ソースとして使う
      cmp-buffer         # バッファ内の単語を補完ソースとして使う
      cmp-path           # ファイルパスを補完ソースとして使う
      luasnip            # スニペットエンジン（nvim-cmp の必須依存）
      cmp_luasnip        # luasnip を補完ソースとして使う

      venv-selector-nvim  # Python 仮想環境をインタラクティブに選択

      tokyonight-nvim
      github-nvim-theme  # Github風のthema

      neo-tree-nvim
      plenary-nvim       # neo-tree の依存ライブラリ
      nvim-web-devicons  # ファイルアイコン（Nerd Font が必要）
      nui-nvim           # neo-tree の UI コンポーネント

      telescope-nvim     # fuzzy finder
      telescope-fzf-native-nvim  # ネイティブ fzf ソーターで高速化

      lualine-nvim       # ステータスライン

      claudecode-nvim
      snacks-nvim        # claudecode-nvim の依存ライブラリ（ターミナル表示）

      toggleterm-nvim    # フローティングターミナル

      gitsigns-nvim      # git 差分をサインカラムに表示

      nvim-scrollbar     # スクロールバー

      auto-save-nvim     # 自動保存

      render-markdown-nvim  # Markdownをバッファ内でレンダリング

      clever-f-vim      # fやtの操作を拡張。日本語検索にも対応。

      (pkgs.vimUtils.buildVimPlugin {
        name = "accelerated-jk-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "rainbowhxch";
          repo = "accelerated-jk.nvim";
          rev = "8fb5dad4ccc1811766cebf16b544038aeeb7806f";
          hash = "sha256-zpjqCARlQU6g50s8wpaqN9xFK4tdUbrxU6MJrQZfSA8=";
        };
      })

      (pkgs.vimUtils.buildVimPlugin {
        name = "close-buffers-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "kazhala";
          repo = "close-buffers.nvim";
          rev = "3acbcad1211572342632a6c0151f839e7dead27f";
          hash = "sha256-/jk38ebxKTlyH3AsrSQWMl/cErmu6threyy/MIrdzD4=";
        };
      })

      (pkgs.vimUtils.buildVimPlugin {
        name = "markdown-table-wrap-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "ice345";
          repo = "markdown-table-wrap.nvim";
          rev = "v1.0.0";
          hash = "sha256-VB2s1r/Lj1p5koM8OOpygxE/Ta9u9bryicolxVSA7G0=";
        };
      })
    ];

  };

  # nix-config/nvim/ の内容を ~/.config/nvim/ にリンクする
  # recursive = true で nvim/ 内のファイルを1つずつリンク（ディレクトリごとではなく）
  xdg.configFile."nvim" = {
    source = ../nvim;
    recursive = true;
  };
}
