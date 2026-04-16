name=mojo

include .env

CHDIR := $(PWD)/terraform/modules/hetzner
PROJECT := $(PWD)/$(name)
TFVARS := $(PROJECT)/default.tfvars
TFSTATE := $(PROJECT)/terraform.tfstate
PLAN := $(PROJECT)/plan.out
TERRAFORM := HCLOUD_TOKEN=$(HCLOUD_TOKEN) tofu

.PHONY: init plan apply destroy output topology deploy encrypt decrypt

init:
	$(TERRAFORM) -chdir=$(CHDIR) init

plan:
	$(TERRAFORM) -chdir=$(CHDIR) plan -var-file=$(TFVARS) -out=$(PLAN) -state=$(TFSTATE)

apply: plan
	$(TERRAFORM) -chdir=$(CHDIR) apply -state=$(TFSTATE) $(PLAN)
	@$(MAKE) --no-print-directory topology

destroy:
	$(TERRAFORM) -chdir=$(CHDIR) destroy -var-file=$(TFVARS) -state=$(TFSTATE)

output:
	$(TERRAFORM) -chdir=$(CHDIR) output -state=$(TFSTATE)

topology:
	@$(TERRAFORM) -chdir=$(CHDIR) output -json -state=$(TFSTATE) | \
	  jq '.server_ips.value // {}' > topology.json
	@echo "Wrote topology.json"

deploy: topology
	@jq -r 'to_entries[] | .key + " " + .value.public_ip' topology.json | \
	while read -r name ip; do \
	  echo "Deploying $$name to $$ip..."; \
	  nix run github:nix-community/nixos-anywhere -- --flake ".#$$name" "root@$$ip"; \
	done

## sops
encrypt:
	sops -e $(TFSTATE) > $(TFSTATE).enc

decrypt:
	sops --input-type json -d $(TFSTATE).enc > $(TFSTATE)
