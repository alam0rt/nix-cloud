# nix-cloud

Thin Terraform (OpenTofu) wrapper for provisioning Hetzner Cloud servers and automatically deploying NixOS via [nixos-anywhere](https://github.com/nix-community/nixos-anywhere).

The goal is **fully declarative infrastructure**: define your NixOS configuration once in [nix-config](../nix-config) (e.g. `sauron`), then use this repo to spin up a Hetzner server and deploy that exact configuration to it. Want a second identical server? Add `sauron_2` and `make apply`.

## How it works

1. **Provision** — OpenTofu creates Hetzner servers, networks, and firewalls via `make apply`
2. **Deploy** — `nixos-anywhere` installs your NixOS configuration onto the provisioned server over SSH
3. **Manage** — Update your NixOS config in `nix-config`, redeploy. The server is cattle, not a pet.

## Quick start

```bash
# 1. Create a .env with your Hetzner API token
echo 'HCLOUD_TOKEN=your-token-here' > .env

# 2. Create a project directory (or use the existing mojo/ example)
mkdir myproject
cp mojo/default.tfvars myproject/default.tfvars
# Edit myproject/default.tfvars with your SSH keys, machine specs, etc.

# 3. Provision
make name=myproject init
make name=myproject apply

# 4. Deploy NixOS
nix run github:nix-community/nixos-anywhere -- \
  --flake .#hetzner-cloud-aarch64 \
  --generate-hardware-config nixos-facter ./facter.json \
  <server-ip>
```

## Project structure

Each deployment is a directory at the repo root (e.g. `mojo/`) containing project-specific tfvars and generated inventory. Terraform modules live in `terraform/modules/hetzner/`. NixOS system configuration (boot, disk layout, base packages) is in the top-level `.nix` files.
