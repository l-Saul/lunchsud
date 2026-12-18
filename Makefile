PROD_BRANCH ?= master
BRANCH := $(shell git rev-parse --abbrev-ref HEAD 2>/dev/null)

.DEFAULT_GOAL := help
.PHONY: help setup dev check build production

help: ## Lista os comandos
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-12s %s\n", $$1, $$2}'

setup: ## Instala as dependências e cria o .env.local a partir do .env.example
	npm ci
	@test -f .env.local || { cp .env.example .env.local; echo "Criei o .env.local a partir do .env.example. Preencha os valores antes do make dev."; }

dev: ## Servidor de desenvolvimento em http://localhost:3000
	npm run dev

check: ## Tipos e lint, os mesmos passos do GitHub Actions
	npm run typecheck
	npm run lint

build: ## Build de produção. Não rode com o make dev aberto: os dois disputam a .next
	npm run build

production: ## Roda o check, faz merge da branch atual na master e dá push: publica em produção
	@test "$(BRANCH)" != "$(PROD_BRANCH)" || { echo "Você já está na $(PROD_BRANCH). Troque para a branch de trabalho antes."; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "Há alterações sem commit. Faça commit ou stash antes."; exit 1; }
	@$(MAKE) --no-print-directory check
	git fetch origin
	git push origin $(BRANCH)
	git checkout $(PROD_BRANCH)
	git pull --ff-only origin $(PROD_BRANCH) || { git checkout $(BRANCH); exit 1; }
	git merge --no-edit $(BRANCH) || { git merge --abort; git checkout $(BRANCH); echo "Conflito no merge. Nada foi publicado."; exit 1; }
	git push origin $(PROD_BRANCH) || { git checkout $(BRANCH); exit 1; }
	git checkout $(BRANCH)
	@echo "$(BRANCH) entrou na $(PROD_BRANCH) e foi publicada."
