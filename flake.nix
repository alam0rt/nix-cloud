{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    systems.url = "github:nix-systems/default";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      flake-utils,
      ...
    }:
    {
      # Import this module in your nix-config for any host targeting Hetzner.
      # It provides: disko disk layout, GRUB/EFI boot, qemu guest profile, openssh.
      # Your nix-config adds everything else (users, packages, services).
      #
      # Usage in nix-config flake.nix:
      #   inputs.nix-cloud.url = "github:alam0rt/nix-cloud";
      #   nixosConfigurations.sauron-2 = nixpkgs.lib.nixosSystem {
      #     modules = [ nix-cloud.nixosModules.hetzner ./hosts/sauron-2.nix ];
      #   };
      nixosModules.hetzner =
        { modulesPath, ... }:
        {
          imports = [
            disko.nixosModules.disko
            (modulesPath + "/installer/scan/not-detected.nix")
            (modulesPath + "/profiles/qemu-guest.nix")
            ./disk-config.nix
          ];
          boot.loader.grub = {
            efiSupport = true;
            efiInstallAsRemovable = true;
          };
          services.openssh.enable = true;
        };

      # Example: LB + web backend. Deploy with:
      #   make name=example apply
      #   make name=example output   # note the private IPs
      #   nixos-anywhere --flake .#example-lb <lb-public-ip>
      #   nixos-anywhere --flake .#example-web <web-public-ip>
      nixosConfigurations.example-lb = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          self.nixosModules.hetzner
          ./examples/lb.nix
          {
            # Set to web server's private IP from `make name=example output`
            lb.backendIp = "10.0.10.2";
          }
        ];
      };

      nixosConfigurations.example-web = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          self.nixosModules.hetzner
          ./examples/web.nix
        ];
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.bashInteractive
            pkgs.opentofu
            pkgs.sops
          ];
        };
      }
    );
}
