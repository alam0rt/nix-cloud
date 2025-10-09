cluster=omar

include .env

CHDIR := $(PWD)/contrib/terraform/hetzner
INVENTORY := $(PWD)/$(cluster)
TFVARS := $(INVENTORY)/default.tfvars
TFSTATE := $(INVENTORY)/terraform.tfstate
PLAN := $(INVENTORY)/plan.out
TERRAFORM := HCLOUD_TOKEN=$(HCLOUD_TOKEN) tofu

HOSTS := $(shell awk '/ansible_host/ {print $$3}' < $(INVENTORY)/inventory.ini | cut -d= -f2)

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

$(INVENTORY)/plan.out: plan

apply: plan
	$(TERRAFORM) -chdir=$(CHDIR) apply -state=$(TFSTATE) $(PLAN)
	cp $(CHDIR)/inventory.ini $(INVENTORY)/inventory.ini

all: apply

## sops
encrypt:
	sops -e $(TFSTATE) > $(TFSTATE).enc

decrypt:
	sops --input-type json -d $(TFSTATE).enc > $(TFSTATE)
