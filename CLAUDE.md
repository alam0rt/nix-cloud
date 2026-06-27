# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repo provisions Hetzner Cloud servers with Terraform/OpenTofu, then installs NixOS onto them with [nixos-anywhere](https://github.com/nix-community/nixos-anywhere) using [disko](https://github.com/nix-community/disko) for declarative partitioning. The Terraform side also emits an Ansible/Kubespray-style `inventory.ini` describing the resulting cluster.

There are two cooperating but loosely-coupled layers:

1. **NixOS image layer** (repo root) — a Nix flake defining `nixosConfigurations` that nixos-anywhere installs onto a target host over SSH.
2. **Infrastructure layer** (`terraform/`, `Makefile`) — provisions Hetzner servers, networks, and firewalls, and renders an inventory.

## Environment & secrets

- Enter the dev shell with `nix develop` (or direnv `.envrc`); it provides `opentofu` (`tofu`), `vendir`, and `sops`. `tofu` is used everywhere, not `terraform`.
- `make` reads `.env` for `HCLOUD_TOKEN`, which is injected into every `tofu` invocation. `.env` is required for any Terraform target.

## NixOS install (flake layer)

Two configurations in `flake.nix`:
- `nixosConfigurations.generic` (x86_64) — uses `hardware-configuration.nix`. Install with:
  `nixos-anywhere --flake .#generic --generate-hardware-config nixos-generate-config ./hardware-configuration.nix <hostname>`
- `nixosConfigurations.hetzner-cloud-aarch64` (aarch64) — uses nixos-facter instead of a hardware config; requires a `facter.json` (the config `throw`s without it). Install with:
  `nixos-anywhere --flake .#hetzner-cloud-aarch64 --generate-hardware-config nixos-facter ./facter.json <hostname>`

`configuration.nix` is the shared system definition (GRUB EFI, openssh, root authorized keys). It accepts an optional `extraPublicKeys` arg used only for unit-testing the module. `disk-config.nix` is the disko layout: GPT with EF02 BIOS-boot + ESP + LVM `pool` VG holding an ext4 root, plus a 16G swap partition. Change `disk-config.nix` to alter partitioning, not the Nix filesystem options directly.

## Infrastructure (Makefile + Terraform)

The Makefile is the entry point; do not run `tofu` by hand unless replicating what the Makefile does (it sets `-chdir`, `-var-file`, `-state`, and the token). Key variable: `name` (default `mojo`) selects the per-environment directory `./$(name)/` which holds that environment's `default.tfvars`, `terraform.tfstate`, `plan.out`, and the generated `inventory.ini`. Terraform code itself lives in `terraform/modules/hetzner` (the `-chdir` target); state and tfvars live in the project dir.

Common targets:
- `make init` — `tofu init` in the module.
- `make plan` — writes `plan.out` into `./$(name)/`.
- `make apply` — runs plan then apply, then copies generated `inventory.ini` back into `./$(name)/`.
- `make destroy`
- `make ssh COMMAND="..."` — runs a command over SSH on every host parsed from `$(name)/inventory.ini` (default user `ubuntu`).
- `make encrypt` / `make decrypt` — sops-encrypt/decrypt the tfstate to/from `terraform.tfstate.enc`. State is committed encrypted.

### Terraform module structure

`terraform/modules/hetzner` (root module) calls `./modules/cluster` and then renders `templates/inventory.tpl` into the inventory file via a `null_resource`/`local-exec`. The `cluster` submodule creates: a private network + subnet, `master` and `worker` `hcloud_server` sets driven by the `machines` map (split by `node_type`), server network attachments, and per-role firewalls (masters allow SSH from `ssh_whitelist`; workers also allow 80/443 from `ingress_whitelist`). Servers get a cloud-init `user_data` that creates the `ubuntu` sudo user with the SSH keys; `user_data` is in `ignore_changes` so editing the template will not force server replacement.

## Gotchas

- `.terraform/` provider/module caches and `mojo/` state files are committed — do not assume they are gitignored artifacts.
- Editing the cloud-init template does not redeploy existing servers (ignored). The NixOS image is installed separately via nixos-anywhere, not by Terraform.
