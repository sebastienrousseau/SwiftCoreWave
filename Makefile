# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT

SWIFT ?= swift
MD_LINT ?= npx --yes markdownlint-cli2@0.24.1

.PHONY: help check build test coverage lint lint-markdown fmt docs api \
	install-check fuzz-replay reproducible hygiene advisories demo clean

help: ## List available tasks
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

check: hygiene advisories lint-markdown lint build coverage api docs install-check fuzz-replay reproducible ## Run every check CI runs

build: ## Build the package
	$(SWIFT) build

test: ## Run the tests
	$(SWIFT) test

coverage: ## Run the tests and enforce the coverage floor
	$(SWIFT) test --enable-code-coverage
	python3 Scripts/check-coverage.py 80

lint: ## Check the Swift formatting
	swiftformat --lint .
	swiftlint --strict

lint-markdown: ## Lint the Markdown files
	$(MD_LINT)

fmt: ## Format the Swift sources
	swiftformat .

docs: ## Build the DocC reference; warnings are errors
	Scripts/build-docs.sh

api: ## Compare the public API with the last release
	Scripts/check-api.sh

install-check: ## Build and run the README's Install and Quick Start
	Scripts/check-install.sh

fuzz-replay: ## Replay the committed fuzz corpus
	Scripts/replay-corpus.sh

reproducible: ## Check that the release archive is reproducible
	Scripts/check-reproducible.sh

hygiene: ## Check the README, links, versions and dependencies
	python3 Scripts/check-readme.py
	python3 Scripts/check-links.py
	python3 Scripts/check-version.py
	python3 Scripts/dependency-gate.py
	python3 Scripts/check-dashes.py

advisories: ## Look up advisories for the pinned Swift packages
	python3 Scripts/advisories.py

demo: install-check ## Render .github/demo.gif from its VHS tape
	vhs .github/demo.tape

clean: ## Remove build artifacts
	$(SWIFT) package clean
