{ ... }:
{
  programs.git = {
    enable = true;
    # 系统包里已经有 git（modules/common/packages.nix），这里只写配置不重复安装。
    package = null;

    settings = {
      user = {
        name = "YorigamiChitose";
        email = "YorigamiChitose@outlook.com";
      };

      # 新仓库默认分支
      init.defaultBranch = "main";

      # 提交信息与交互式操作使用 helix
      core.editor = "hx";

      # pull 时默认 rebase 而不是 merge
      pull.rebase = true;

      # rebase 前自动 stash 工作区改动，结束后恢复
      rebase.autoStash = true;

      # 冲突标记包含共同祖先，比默认 diff3 更好读
      merge.conflictStyle = "zdiff3";
    };
  };
}
