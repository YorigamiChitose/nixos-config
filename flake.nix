{
  description = "Modular NixOS configurations for WSL, desktop and NAS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 声明式 Helix/steelix 配置与 Steel 插件管理（提供 programs.nhx）。
    nhx = {
      url = "github:Ra77a3l3-jar/nhx/d04fba43d3ba2cd8cc0e8bcf31eff84392b5e7d7";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 密钥管理：解密 age 加密的 secret。
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 声明式 Mihomo 服务、TUN 和 Web 面板。
    # Fork with runtime TUN, secretFile and subscriptionUrlFile support.
    clashix = {
      url = "github:YorigamiChitose/clashix/529500d596fded5129639f60949167000bc51a41";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";

      mkHost =
        hostModule:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            home-manager.nixosModules.home-manager
            hostModule
          ];
        };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosConfigurations = {
        wsl = mkHost ./hosts/wsl;
        desktop = mkHost ./hosts/desktop;
        nas = mkHost ./hosts/nas;
      };
    };
}
