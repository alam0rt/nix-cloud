# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Thin OpenTofu wrapper for provisioning Hetzner Cloud servers, paired with a NixOS module for deploying via nixos-anywhere. The intent is fully declarative infrastructure: NixOS system configs live in the sibling `nix-config` repo, and this repo provides the Hetzner-specific provisioning + boot layer.

## Dev Environment

Uses direnv + Nix flake dev shell. The shell provides: `opentofu`, `sops`, and `bashInteractive`.

## Commands

All Makefile commands use OpenTofu (invoked as `tofu`, not `terraform`). The `HCLOUD_TOKEN` is loaded from `.env`.

```bash
# Set active project (default: mojo)
make name=mojo <target>

# Infrastructure lifecycle
make init          # tofu init
make plan          # tofu plan with project-specific tfvars/state
make apply         # plan + apply
make destroy       # tear down infrastructure
make output        # show server IPs from tofu state

# State encryption (sops)
make encrypt       # encrypt terraform.tfstate -> terraform.tfstate.enc
make decrypt       # decrypt terraform.tfstate.enc -> terraform.tfstate
```

## Architecture

**Project pattern**: Each deployment is a named directory at the repo root (e.g., `mojo/`) containing:
- `default.tfvars` — project-specific variables (prefix, zone, machines, SSH keys, firewall whitelists)
- `terraform.tfstate` / `terraform.tfstate.enc` — per-project state (gitignored; encrypted version committed)

**Terraform module** (`terraform/modules/hetzner/`): provisions Hetzner servers, a private network + subnet, and a firewall (SSH + HTTP/HTTPS). Servers get cloud-init with an `ubuntu` user for initial SSH access before nixos-anywhere takes over.

**Flake outputs**:
- `nixosModules.hetzner` — NixOS module providing disko disk layout, GRUB/EFI boot, qemu guest profile, and openssh. Import this in `nix-config` for any host targeting Hetzner.
- `devShells.default` — dev shell with tofu and sops.

**Deploying NixOS**: after provisioning with `make apply`, deploy from `nix-config`:
```bash
nix run github:nix-community/nixos-anywhere -- --flake ../nix-config#sauron <server-ip>
```

## Key Details

- Machines are defined as a map in tfvars with `size` and `image`
- `disk-config.nix` — disko partitioning: GPT with boot/ESP/LVM root (ext4) + 16G swap
- Firewall allows SSH from `ssh_whitelist`, ports 80/443 from `ingress_whitelist`
- Private network defaults: `10.0.0.0/16` with `10.0.10.0/24` subnet
- Hetzner provider pinned to `1.38.2`
