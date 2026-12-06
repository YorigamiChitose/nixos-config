{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Python
    python3
    python3Packages.pip
    python3Packages.virtualenv
    python3Packages.python-lsp-server
    ruff
    uv

    # C / C++
    gcc
    gnumake
    cmake
    gdb
    pkg-config
    clang-tools

    # Rust：工具链交给 rustup 按项目安装（rust-toolchain.toml、裸机 riscv 目标等场景
    # nixpkgs 的单一 stable 覆盖不了），nixpkgs 只保留编辑器用的 rust-analyzer。
    rustup
    # rust-analyzer

    # Nix 配置编辑
    nixd
    nixfmt

    # 密钥管理（sops-nix 迁移用）
    sops
    age
  ];
}
