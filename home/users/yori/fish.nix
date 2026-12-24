{ ... }:
{
  programs.fish = {
    # 提示符：用户@主机、当前路径、仓库分支与状态、虚拟环境名、箭头。
    functions.fish_prompt = {
      body = ''
        if not set -q VIRTUAL_ENV_DISABLE_PROMPT
          set -g VIRTUAL_ENV_DISABLE_PROMPT true
        end

        set_color yellow
        printf '%s' $USER
        set_color --reset
        printf ' at '

        set_color magenta
        echo -n (prompt_hostname)
        set_color --reset
        printf ' in '

        set_color $fish_color_cwd
        printf '%s' (prompt_pwd)
        set_color --reset

        # 跟随路径的仓库信息（分支 + 脏/暂存状态），不在 git 仓库时为空。
        printf '%s' (fish_git_prompt)

        # Line 2
        echo
        if test -n "$VIRTUAL_ENV"
          printf "(%s) " (set_color blue)(path basename $VIRTUAL_ENV)(set_color --reset)
        end
        printf '↪ '
        set_color --reset
      '';
    };

    # 当前 shell 及其子进程的代理开关。只影响从这个 fish 启动的命令；
    # GUI（Edge 等）和 niri/waybar/fuzzel 启动的程序不继承，需用 TUN 模式。
    functions.proxy-on = {
      body = ''
        set -gx http_proxy http://127.0.0.1:7890
        set -gx https_proxy $http_proxy
        set -gx all_proxy socks5://127.0.0.1:7890
        set -gx no_proxy localhost,127.0.0.1,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,169.254.0.0/16,.local,.lan
        echo "proxy on: $http_proxy"
      '';
    };

    functions.proxy-off = {
      body = ''
        set -eg http_proxy https_proxy all_proxy no_proxy
        echo "proxy off"
      '';
    };

    functions.proxy-toggle = {
      body = ''
        if set -q http_proxy
          proxy-off
        else
          proxy-on
        end
      '';
    };

    functions.proxy-status = {
      body = ''
        if set -q http_proxy
          echo "proxy on: $http_proxy"
          echo "all_proxy: $all_proxy"
          echo "no_proxy: $no_proxy"
        else
          echo "proxy off"
        end
      '';
    };

    # 固定配色，不依赖 fish_config 的交互式配置。
    interactiveShellInit = ''
      # fish_git_prompt：显示分支与工作区状态，颜色与上面提示符保持一致。
      set --global __fish_git_prompt_showdirtystate yes
      set --global __fish_git_prompt_showstashstate yes
      set --global __fish_git_prompt_color_branch magenta
      set --global __fish_git_prompt_color_dirtystate red
      set --global __fish_git_prompt_color_stashstate green

      set --global fish_color_autosuggestion 969896
      set --global fish_color_cancel --reverse
      set --global fish_color_command c397d8
      set --global fish_color_comment e7c547
      set --global fish_color_cwd green
      set --global fish_color_cwd_root red
      set --global fish_color_end c397d8
      set --global fish_color_error d54e53
      set --global fish_color_escape 00a6b2
      set --global fish_color_gray
      set --global fish_color_history_current --bold
      set --global fish_color_host --reset
      set --global fish_color_host_remote yellow
      set --global fish_color_keyword
      set --global fish_color_normal --reset
      set --global fish_color_operator 00a6b2
      set --global fish_color_option
      set --global fish_color_param 7aa6da
      set --global fish_color_quote b9ca4a
      set --global fish_color_redirection 70c0b1
      set --global fish_color_search_match white --bold --background=brblack
      set --global fish_color_selection white --bold --background=brblack
      set --global fish_color_status red
      set --global fish_color_user brgreen
      set --global fish_color_valid_path --underline=single
      set --global fish_pager_color_background
      set --global fish_pager_color_completion --reset
      set --global fish_pager_color_description B3A06D
      set --global fish_pager_color_prefix --bold --underline=single
      set --global fish_pager_color_progress brwhite --bold --background=cyan
      set --global fish_pager_color_secondary_background
      set --global fish_pager_color_secondary_completion
      set --global fish_pager_color_secondary_description
      set --global fish_pager_color_secondary_prefix
      set --global fish_pager_color_selected_background --background=brblack
      set --global fish_pager_color_selected_completion
      set --global fish_pager_color_selected_description
      set --global fish_pager_color_selected_prefix
    '';
  };
}
