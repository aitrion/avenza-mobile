# AVENZA mobile workspace. Run `make help` for the targets.
#
# Formatting and analysis are scoped to the workspace packages on purpose:
# .fvm/ contains a symlink to the whole Flutter SDK.

FLUTTER ?= fvm flutter
DART    ?= fvm dart
PACKAGES := packages/avenza_core apps/customer
CUSTOMER := apps/customer

.DEFAULT_GOAL := help
.PHONY: help get fmt fmt-check analyze test check run-ios run-android run-device test-integration clean

help: ## List targets
	@grep -E '^[a-z-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

get: ## Resolve dependencies for the whole workspace
	$(FLUTTER) pub get

fmt: ## Format all Dart code
	$(DART) format $(PACKAGES)

fmt-check: ## Fail if any Dart file is not formatted
	$(DART) format --output=none --set-exit-if-changed $(PACKAGES)

analyze: ## Static analysis (infos are fatal)
	@for p in $(PACKAGES); do echo "==> analyze $$p"; (cd $$p && $(FLUTTER) analyze --fatal-infos) || exit 1; done

test: ## Unit and widget tests with coverage
	@for p in $(PACKAGES); do echo "==> test $$p"; (cd $$p && $(FLUTTER) test --coverage) || exit 1; done

check: fmt-check analyze test ## What CI runs

run-ios: ## Run the customer app on the iOS simulator (API on localhost:8080)
	cd $(CUSTOMER) && $(FLUTTER) run --dart-define-from-file=config/dev.json

run-android: ## Run the customer app on the Android emulator (API via 10.0.2.2)
	cd $(CUSTOMER) && $(FLUTTER) run --dart-define-from-file=config/dev.android.json

run-device: ## Run on a physical device using config/dev.local.json
	cd $(CUSTOMER) && $(FLUTTER) run --dart-define-from-file=config/dev.local.json

test-integration: ## Integration tests on a running simulator/emulator/device
	cd $(CUSTOMER) && $(FLUTTER) test integration_test --dart-define-from-file=config/dev.json

clean: ## Remove build outputs
	@for p in $(PACKAGES); do (cd $$p && $(FLUTTER) clean); done
