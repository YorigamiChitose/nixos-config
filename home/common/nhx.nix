{
  config,
  lib,
  pkgs,
  ...
}:
let
  # nixpkgs 的 steelix 把 HELIX_RUNTIME 与 HELIX_DEFAULT_RUNTIME 都指向只含
  # grammars + queries 的 helix.runtime，themes 与 tutor 因此不可见。
  # 这里拼一个完整 runtime 并用它包装 hx，主题与 :tutor 才能工作；
  # 只重打包二进制，不改构建输入，steelix 本体仍命中二进制缓存。
  steelixRuntime = pkgs.runCommand "steelix-runtime" { } ''
    mkdir -p $out
    ln -s ${pkgs.helix.runtime}/grammars $out/grammars
    ln -s ${pkgs.helix.runtime}/queries $out/queries
    ln -s ${pkgs.steelix.unwrapped.src}/runtime/themes $out/themes
    ln -s ${pkgs.steelix.unwrapped.src}/runtime/tutor $out/tutor
  '';

  steelix = pkgs.symlinkJoin {
    name = "steelix-${pkgs.steelix.version}";
    paths = [ pkgs.steelix ];
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    postBuild = ''
      rm -f $out/bin/hx
      makeBinaryWrapper ${pkgs.steelix}/bin/.hx-wrapped $out/bin/hx \
        --inherit-argv0 \
        --set HELIX_RUNTIME ${steelixRuntime}
    '';
    inherit (pkgs.steelix) meta passthru;
  };

  # nixd 需要仓库的绝对路径去求值本 flake，从而对 options 提供补全与文档。
  # 作为 option 暴露，仓库换位置或某台主机放在别处时由 host 覆盖。
  flake = ''(builtins.getFlake "${config.my.editor.flakePath}")'';
in
{
  options.my.editor.flakePath = lib.mkOption {
    type = lib.types.str;
    default = "/home/yori/nixos-config";
    description = "供 nixd 求值本 flake 的仓库绝对路径。";
  };

  config = {
    # nhx：声明式 Helix/steelix 配置与 Steel 插件管理，生成 ~/.config/helix/init.scm。
    # 与 programs.helix 互斥：两者都写 ~/.config/helix/config.toml。
    programs.nhx = {
      enable = true;
      package = steelix;

      settings = {
        theme = "tokyonight";

        editor = {
          line-number = "relative";
          bufferline = "multiple";
          cursorline = true;
          true-color = true;
          auto-save = true;
          auto-format = true;
          color-modes = true;
          mouse = true;
          scrolloff = 8;
          rulers = [
            80
            100
            120
          ];
          popup-border = "all";
          trim-trailing-whitespace = true;
          indent-heuristic = "hybrid";
          rainbow-brackets = true;

          cursor-shape = {
            insert = "bar";
            normal = "block";
            select = "underline";
          };

          lsp = {
            display-messages = true;
            display-inlay-hints = true;
            auto-signature-help = true;
          };

          # 诊断不只在 gutter：行尾提示 + 当前行内联，写配置时能直接看到 nixd 的报错。
          end-of-line-diagnostics = "hint";
          inline-diagnostics.cursor-line = "hint";

          indent-guides = {
            render = true;
          };

          soft-wrap = {
            enable = true;
          };
        };

        keys.normal = {
          "A-w" = ":write";
          "A-q" = ":quit";
          "A-r" = ":format";
        };
      };

      languages = {
        language = [
          {
            name = "nix";
            auto-format = true;
            # language-servers 会整体替换 Helix 的默认值，所以这里要显式写出。
            language-servers = [ "nixd" ];
            formatter = {
              # stdin 形式的 nixfmt 需要显式 -。
              command = lib.getExe pkgs.nixfmt;
              args = [ "-" ];
            };
          }
          {
            name = "python";
            auto-format = true;
            language-servers = [
              "ruff"
              "pylsp"
            ];
            formatter = {
              command = lib.getExe pkgs.ruff;
              args = [
                "format"
                "--stdin-filename"
                "%{buffer_name}"
                "-"
              ];
            };
          }
          {
            name = "c";
            auto-format = true;
            formatter = {
              command = lib.getExe' pkgs.clang-tools "clang-format";
              args = [ "--style=file" ];
            };
          }
          {
            name = "cpp";
            auto-format = true;
            formatter = {
              command = lib.getExe' pkgs.clang-tools "clang-format";
              args = [ "--style=file" ];
            };
          }
          {
            name = "rust";
            auto-format = true;
            language-servers = [ "rust-analyzer" ];
          }
        ];

        language-server.nixd = {
          command = lib.getExe pkgs.nixd;
          config.nixd = {
            nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
            options = {
              # 取 wsl 主机的 options 即可：nhx/home-manager 的选项定义在各主机间一致。
              nixos.expr = "${flake}.nixosConfigurations.wsl.options";
              home-manager.expr = "${flake}.nixosConfigurations.wsl.options.home-manager.users.yori.getSubOptions [ ]";
            };
          };
        };
      };
      steel = {
        enable = true;
        # 为 .scm 文件启用 steel-language-server（二进制在下面的 home.packages 里）。
        lsp.enable = true;

        # grove 不会自动启动，必须调用 grove-start!。
        # 用 focused 可见性：平时不占 32 列，Space e 聚焦即可出现。
        # icons 关掉以免终端缺少 Nerd Font 3.3 时显示方块；有字体可改成 #t。
        # 键位统一用 Steel 定义：这样 space 菜单里的说明才能取到插件的文档字符串，
        # 而 config.toml 里绑定的 :plugin-command 只会显示 Undocumented plugin command。
        extra = ''
          (grove-start! #:icons #f #:guides #t #:side 'left #:width 32 #:visibility 'focused)

          ;; showkeys-toggle 自身没有文档，包一层让 space 菜单里有说明。
          ;;@doc
          ;; Toggle the on-screen key display.
          (define (toggle-showkeys) (showkeys-toggle))

          (keymap (global)
            (normal
              (space
                (e ":grove-focus!")
                (E ":grove-visibility-toggle!")
                (K ":toggle-showkeys")
                (t
                  (o ":open-term")
                  (h ":hide-terminal")
                  (n ":new-term")
                  (s ":switch-term")
                  (k ":kill-active-terminal"))
                (o
                  (o ":oil")
                  (e ":oil-enter")
                  (b ":oil-up")
                  (g ":oil-root")
                  (s ":oil-save")
                  (r ":oil-refresh")
                  (q ":oil-close")
                  (h ":oil-toggle-hidden")
                  (i ":oil-toggle-git-ignored")
                  (t ":oil-toggle-metadata")
                  (m
                    (y ":oil-yank")
                    (x ":oil-cut")
                    (p ":oil-paste")
                    (c ":oil-clipboard-clear"))))))
        '';
      };

      plugins = {
        steel-pty = {
          enable = true;
          # 插件入口是 term.scm，与目录名不同，需显式指定 requirePath。
          requirePath = "steel-pty/term.scm";
        };

        # 共享图标库，主要作为其他插件的依赖。
        glyph.enable = true;

        # 侧边文件树（grove-start! 在 steel.extra 里调用）。
        grove.enable = true;

        # 屏幕上显示按下的键；上游入口是 showkeys/showkeys.scm（目录名无连字符）。
        show-keys = {
          enable = true;
          requirePath = "showkeys/showkeys.scm";
        };

        # buffer 内文件管理器，:oil 打开。
        oil.enable = true;
      };
    };

    # steel.lsp 生成的 define-lsp 直接按名字找这个可执行文件。
    home.packages = [ pkgs.steel-language-server ];
  };
}
