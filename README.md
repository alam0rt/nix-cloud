# nixos-anywhere-examples

Provision [Hetzner Cloud](https://www.hetzner.com/cloud) servers with Terraform/OpenTofu and
install [NixOS](https://nixos.org/) onto them using
[nixos-anywhere](https://github.com/nix-community/nixos-anywhere) and
[disko](https://github.com/nix-community/disko).

The repo has two cooperating layers:

1. **NixOS image** (repo root) — a Nix flake whose `nixosConfigurations` are installed onto a
   target host over SSH by nixos-anywhere. `disk-config.nix` declares the disk layout (disko)
   and `configuration.nix` the shared system config.
2. **Infrastructure** (`terraform/`, `Makefile`) — provisions Hetzner servers, networks, and
   firewalls, and renders an Ansible/Kubespray-style `inventory.ini`.

## Requirements

- [Nix](https://nixos.org/download) with flakes enabled.
- A Hetzner Cloud API token.

Enter the dev shell (provides `opentofu`/`tofu`, `vendir`, `sops`):

```sh
nix develop   # or use direnv (.envrc)
```

## Installing NixOS

Check [flake.nix](flake.nix) for the configurations. Two are defined:

```sh
# generic x86_64 (uses hardware-configuration.nix)
nix run github:nix-community/nixos-anywhere -- \
  --flake .#generic \
  --generate-hardware-config nixos-generate-config ./hardware-configuration.nix <hostname>

# aarch64 with nixos-facter (uses facter.json)
nix run github:nix-community/nixos-anywhere -- \
  --flake .#hetzner-cloud-aarch64 \
  --generate-hardware-config nixos-facter ./facter.json <hostname>
```

## Provisioning infrastructure

The `Makefile` is the entry point and reads `HCLOUD_TOKEN` from a `.env` file:

```sh
echo 'HCLOUD_TOKEN=...' > .env
```

The `name` variable (default `mojo`) selects a per-environment directory `./$(name)/` holding
that environment's `default.tfvars`, `terraform.tfstate`, and generated `inventory.ini`.
Terraform code lives in `terraform/modules/hetzner`.

```sh
make init       # tofu init
make plan       # writes ./$(name)/plan.out
make apply      # apply, then copy generated inventory.ini back
make destroy
make ssh COMMAND="uptime"   # run a command on every host in the inventory
```

State is committed encrypted with [sops](https://github.com/getsops/sops):

```sh
make encrypt    # terraform.tfstate -> terraform.tfstate.enc
make decrypt
```

See [CLAUDE.md](CLAUDE.md) for a fuller architecture walkthrough.
