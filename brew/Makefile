SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DELETE_ON_ERROR:
.DEFAULT_GOAL := help

.PHONY: help update install prune

help: ## List available targets
	@if [ -t 1 ] && [ -z "$${CI-}" ] && [ -z "$${NO_COLOR-}" ]; then C=$$(printf '\033[36m'); R=$$(printf '\033[0m'); else C=''; R=''; fi; \
	grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk -v c="$$C" -v r="$$R" 'BEGIN { FS = ":.*?## " } { printf "  %s%-14s%s %s\n", c, $$1, r, $$2 }'

update: ## Dump installed packages into Brewfile and show the diff
	@brew bundle dump --force
	@git --no-pager diff Brewfile

install: ## Install everything listed in the Brewfile
	@brew bundle install

prune: ## List unlisted packages, then uninstall them after confirmation
	@status=0; brew bundle cleanup || status=$$?; \
	if [ $$status -eq 1 ]; then \
		echo '==> Prune cancelled, nothing was removed.'; \
	else \
		exit $$status; \
	fi
