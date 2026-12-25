{ ... }:
{
  programs.git = {
    enable = true;
    # git 已由 modules/common/packages.nix 装在系统里，这里只写配置。
    package = null;

    settings = {
      user = {
        name = "YorigamiChitose";
        email = "YorigamiChitose@outlook.com";
      };

      init.defaultBranch = "main";
      core.editor = "hx";
      pull.rebase = true;
      rebase.autoStash = true;
      # 冲突标记包含共同祖先，比默认 diff3 好读。
      merge.conflictStyle = "zdiff3";
    };
  };
}
