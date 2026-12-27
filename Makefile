.PHONY: help infra kubeconfig bootstrapp all

help:
		@echo "available commands:"
		@echo "		make infra 		- create or update infrastructure (VM)"
		@echo "		make kubeconfig	- get Kubeconfig via SSH from VM"
		@echo "		make bootstrap	- install ArgoCD via helm provider"
		@echo "		make all		- entire process (infra->kubeconfig->bootstrap)"

infra:
		terraform -chdir=01-infra apply
		
kubeconfig:
		./scripts/fetch-kubeconfig.sh

bootstrap:
		terraform -chdir=02-boostrap apply

all: infra kubeconfig boostrap