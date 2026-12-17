SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

CONTAINER_ENGINE ?= podman
CONTAINER_IMAGE  ?= localhost/cuore-test:latest

# Our own scripts. Upstream's code keeps upstream's conventions and is checked
# by upstream's test suite instead (D67).
OUR_SCRIPTS = install.sh tools/rebrand tools/private-terms tools/upstream-pick tools/upstream-review tools/po-update tools/shellcheck-all tools/theme-from-base16 \
	tests/all $(wildcard tests/*-test.sh) \
	test/shell.d/version-channel-test.sh test/shell.d/update-env-test.sh test/shell.d/first-run-update-notice-test.sh test/shell.d/display-toggle-test.sh test/shell.d/save-log-test.sh tests/workflows-test.sh \
	test/shell.d/signing-key-test.sh test/shell.d/shipped-themes-test.sh test/shell.d/window-close-ask-test.sh test/shell.d/theme-switch-first-background-test.sh test/shell.d/monitor-arrange-test.sh test/shell.d/monitor-setup-test.sh test/shell.d/private-terms-test.sh test/shell.d/monitor-save-order-test.sh test/shell.d/sddm-build-migration-test.sh test/shell.d/monitor-first-scale-test.sh test/shell.d/monitor-scaling-own-rule-test.sh test/shell.d/panel-pointer-cursor-test.sh test/shell.d/notification-sound-test.sh test/shell.d/function-row-keys-test.sh test/shell.d/package-names-test.sh test/shell.d/pointer-settings-test.sh test/shell.d/screensaver-first-size-test.sh test/shell.d/reminder-on-time-test.sh test/shell.d/keyboard-light-indicator-test.sh test/shell.d/removed-theme-migration-test.sh test/shell.d/theme-make-test.sh test/shell.d/session-shell-sync-test.sh test/shell.d/touchpad-scroll-default-test.sh test/shell.d/pkg-add-stale-list-test.sh \
	test/shell.d/branding-test.sh test/shell.d/base-packages-test.sh test/shell.d/firewall-choices-test.sh test/shell.d/theme-browser-choice-test.sh test/shell.d/hardware-options-test.sh test/shell.d/network-choices-test.sh test/shell.d/first-login-test.sh test/shell.d/screensaver-heartbeat-test.sh bin/cuore-heartbeat test/shell.d/neovim-colors-test.sh test/shell.d/aur-packages-test.sh test/shell.d/editor-default-test.sh test/shell.d/catalog-test.sh test/shell.d/choose-test.sh bin/cuore-choose test/shell.d/app-bindings-test.sh test/shell.d/overview-test.sh test/shell.d/no-owner-handover-test.sh test/shell.d/region-test.sh test/shell.d/terminal-choice-test.sh test/shell.d/screenshot-editor-test.sh test/shell.d/community-files-test.sh test/shell.d/high-contrast-test.sh test/shell.d/cursor-size-test.sh test/shell.d/install-look-test.sh test/shell.d/qt612-palette-test.sh test/shell.d/snapshot-notice-test.sh test/shell.d/upstream-2026-11-test.sh test/shell.d/extras-assumed-test.sh bin/cuore-snapshot-notice bin/cuore-display-cursor-size bin/cuore-capture-edit bin/cuore-region-set bin/cuore-menu-region bin/cuore-launch-webapp bin/cuore-firewall-refresh bin/cuore-install-docker bin/cuore-remove-docker tools/brand-assets

include tools.mk

.PHONY: help
help: ## Show this help
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | sed -E 's/^([a-z-]+):.*## /\1\t/' | sort | awk -F'\t' '{printf "  %-16s %s\n", $$1, $$2}'

.PHONY: lint
lint: $(SHFMT_STAMP) $(SHELLCHECK_STAMP) ## shellcheck and shfmt on our scripts; shellcheck on all against its baseline
	$(SHELLCHECK) $(OUR_SCRIPTS)
	$(SHFMT) -d $(OUR_SCRIPTS)
	SHELLCHECK=$(SHELLCHECK) tools/shellcheck-all

.PHONY: test
test: ## Run our tests and upstream's suite in an Arch container (no network)
	$(CONTAINER_ENGINE) build -q -t $(CONTAINER_IMAGE) -f tests/Containerfile . >/dev/null
	$(CONTAINER_ENGINE) run --rm --network=none $(CONTAINER_IMAGE)

.PHONY: test-local
test-local: ## Run our own tests directly (throwaway folders; changes nothing)
	bash tests/all

.PHONY: security
security: $(GITLEAKS_STAMP) ## Scan the tree and history for secrets
	$(GITLEAKS) dir --no-banner --redact --config .gitleaks.toml .
	# Our branches and origin's only: the upstream remote (tools/upstream-pick fetches it)
	# holds upstream's own history, which isn't ours to scan or to fix (D141).
	$(GITLEAKS) git --no-banner --redact --config .gitleaks.toml --log-opts="--branches --remotes=origin" .
	# Nothing personal in the tracked files; skipped where there is no list.
	tools/private-terms

.PHONY: check
check: lint test security ## Everything a change needs to pass
