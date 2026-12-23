.PHONY: get test analyze update-goldens verify-goldens install-hooks publish-check

# Prefer the Flutter pinned by .fvmrc; CI has no fvm and installs that version itself.
FLUTTER := $(shell command -v fvm >/dev/null 2>&1 && echo "fvm flutter" || echo flutter)

get:  ## Fetch dependencies for the package and the example app
	@$(FLUTTER) pub get
	@cd example && $(FLUTTER) pub get

test:  ## Run all widget + golden tests
	@$(FLUTTER) test

analyze:  ## Static analysis
	@$(FLUTTER) analyze

update-goldens:  ## Regenerate goldens only for changed components
	@./tool/update_goldens.sh

verify-goldens:  ## Fail if goldens don't match current renders
	@$(FLUTTER) test

install-hooks:  ## Install git pre-commit hook (run once after cloning)
	@hooks="$$(git rev-parse --git-path hooks)" && mkdir -p "$$hooks" && \
		cp tool/pre_commit_goldens.sh "$$hooks/pre-commit" && chmod +x "$$hooks/pre-commit"
	@echo "Git pre-commit hook installed."

publish-check:  ## Check the pub.dev archive without publishing
	@$(FLUTTER) pub publish --dry-run
