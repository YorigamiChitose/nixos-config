{
  config,
  lib,
  pkgs,
  ...
}:
let
  # nixpkgs 的 steelix 把 HELIX_RUNTIME 指向只含 grammars + queries 的 helix.runtime，
  # themes 与 tutor 因此不可见。这里拼一个完整 runtime 并用它包装 hx；只重打包
  # 二进制，不改构建输入，steelix 本体仍命中二进制缓存。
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

  # nixd 要拿仓库的绝对路径去求值本 flake，才能对 options 提供补全与文档。
  flake = ''(builtins.getFlake "${config.my.editor.flakePath}")'';

  clangFormat = {
    command = lib.getExe' pkgs.clang-tools "clang-format";
    args = [ "--style=file" ];
  };
in
{
  options.my.editor.flakePath = lib.mkOption {
    type = lib.types.str;
    default = "/home/yori/nixos-config";
    description = "供 nixd 求值本 flake 的仓库绝对路径。";
  };

  config = {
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

          # 行尾 + 当前行内联提示，写配置时能直接看到 nixd 的报错。
          end-of-line-diagnostics = "hint";
          inline-diagnostics.cursor-line = "hint";

          indent-guides.render = true;
          soft-wrap.enable = true;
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
            # language-servers 会整体替换 Helix 默认值，所以要显式写出。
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
            formatter = clangFormat;
          }
          {
            name = "cpp";
            auto-format = true;
            formatter = clangFormat;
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
              # 各主机的 options 定义一致，取 wsl 的即可。
              nixos.expr = "${flake}.nixosConfigurations.wsl.options";
              home-manager.expr = "${flake}.nixosConfigurations.wsl.options.home-manager.users.yori.getSubOptions [ ]";
            };
          };
        };
      };

      steel = {
        enable = true;
        lsp.enable = true;

        # 插件入口与键位统一用 Steel 定义：这样 space 菜单能取到插件的文档字符串，
        # 而 config.toml 里的 :plugin-command 只会显示 Undocumented plugin command。
        extra = builtins.readFile ./helix/steel-extra.scm;
      };

      plugins = {
        steel-pty = {
          enable = true;
          # 入口是 term.scm，与目录名不同。
          requirePath = "steel-pty/term.scm";
        };

        glyph.enable = true;
        grove.enable = true;

        show-keys = {
          enable = true;
          # 上游入口是 showkeys/showkeys.scm（目录名无连字符）。
          requirePath = "showkeys/showkeys.scm";
        };

        oil.enable = true;
      };
    };

    # steel.lsp 生成的 define-lsp 按名字找这个可执行文件。
    home.packages = [ pkgs.steel-language-server ];
  };
}
