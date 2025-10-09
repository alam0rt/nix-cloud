name=mojo

include .env

CHDIR := $(PWD)/terraform/modules/hetzner
PROJECT := $(PWD)/$(name)
TFVARS := $(PROJECT)/default.tfvars
TFSTATE := $(PROJECT)/terraform.tfstate
PLAN := $(PROJECT)/plan.out
TERRAFORM := HCLOUD_TOKEN=$(HCLOUD_TOKEN) tofu

HOSTS := $(shell awk '/ansible_host/ {print $$3}' < $(PROJECT)/inventory.ini | cut -d= -f2)

COMMAND := who

.PHONY: all plan apply decrypt encrypt init upgrade_cluster ssh restart-nginx-proxy help facts scale remove_node

ssh:
	@for host in $(HOSTS); do ssh -t ubuntu@$$host "$(COMMAND)"; done

vendor/:
	vendir sync

## terraform
init:
	$(TERRAFORM) -chdir=$(CHDIR) init

plan:
	$(TERRAFORM) -chdir=$(CHDIR) plan -var-file=$(TFVARS) -out=$(PLAN) -state=$(TFSTATE)

$(PROJECT)/plan.out: plan

apply: plan
	$(TERRAFORM) -chdir=$(CHDIR) apply -state=$(TFSTATE) $(PLAN)
	cp $(CHDIR)/inventory.ini $(PROJECT)/inventory.ini

destroy:
	$(TERRAFORM) -chdir=$(CHDIR) destroy -var-file=$(TFVARS) -state=$(TFSTATE)

all: apply

## sops
encrypt:
	sops -e $(TFSTATE) > $(TFSTATE).enc

decrypt:
	sops --input-type json -d $(TFSTATE).enc > $(TFSTATE)
