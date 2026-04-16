name=mojo

include .env

CHDIR := $(PWD)/terraform/modules/hetzner
PROJECT := $(PWD)/$(name)
TFVARS := $(PROJECT)/default.tfvars
TFSTATE := $(PROJECT)/terraform.tfstate
PLAN := $(PROJECT)/plan.out
TERRAFORM := HCLOUD_TOKEN=$(HCLOUD_TOKEN) tofu

.PHONY: init plan apply destroy output encrypt decrypt

init:
	$(TERRAFORM) -chdir=$(CHDIR) init

plan:
	$(TERRAFORM) -chdir=$(CHDIR) plan -var-file=$(TFVARS) -out=$(PLAN) -state=$(TFSTATE)

apply: plan
	$(TERRAFORM) -chdir=$(CHDIR) apply -state=$(TFSTATE) $(PLAN)

destroy:
	$(TERRAFORM) -chdir=$(CHDIR) destroy -var-file=$(TFVARS) -state=$(TFSTATE)

output:
	$(TERRAFORM) -chdir=$(CHDIR) output -state=$(TFSTATE)

## sops
encrypt:
	sops -e $(TFSTATE) > $(TFSTATE).enc

decrypt:
	sops --input-type json -d $(TFSTATE).enc > $(TFSTATE)
