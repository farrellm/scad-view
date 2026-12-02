.PHONY: help install setup typecheck build dev start deploy logs status

# Directory of models to serve for `make dev` / `make start`. The systemd unit
# (scad-view.service) names its own root and does not read this.
ROOT ?= $(HOME)/workspace/hascad

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-12s\033[0m %s\n", $$1, $$2}'

install: ## Install npm dependencies
	npm install

setup: ## Download openscad.js + openscad.wasm into web/public/wasm (once)
	npm run setup

typecheck: ## tsc --noEmit (the only static check)
	npm run typecheck

build: ## Build the web app into web/dist
	npm run build

dev: ## API on :8173 + Vite on :5273, serving $(ROOT)
	npm run dev -- $(ROOT)

start: build ## Build, then serve web/dist + the API on :8173 for $(ROOT)
	npm start -- $(ROOT)

# ── Deploy ────────────────────────────────────────────────────────────────────

deploy: build ## Build and restart the systemd user unit
	systemctl --user restart scad-view

logs: ## Follow the systemd unit's logs
	journalctl --user -u scad-view -f

status: ## Show the systemd unit's status
	systemctl --user status scad-view
