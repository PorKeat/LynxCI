# LynxCI Makefile
#
# Quick start:
#   make run     install dependencies, generate secrets, and start everything
#   make dev     run the server and UI with live reload
#   make build   build the UI and all binaries into dist/
#
# Run `make help` for every target.

# renovate: datasource=github-releases depName=mvdan/gofumpt
GOFUMPT_VERSION := v0.12.0
# renovate: datasource=github-releases depName=golangci/golangci-lint
GOLANGCI_LINT_VERSION := v2.15.0
# renovate: datasource=docker depName=docker.io/techknowlogick/xgo
XGO_VERSION := go-1.27.x

GO ?= go
PNPM ?= pnpm
DOCKER ?= docker

# ---------------------------------------------------------------------------
# Local development ports
# ---------------------------------------------------------------------------
SERVER_PORT ?= 8000
GRPC_PORT ?= 9000
UI_PORT ?= 8010
FORGE_PORT ?= 3001

# Server proxy to the Vite dev server (used by `make dev`).
DEV_PROXY ?= http://localhost:$(UI_PORT)
# Vite proxy back to a running server (used by `make ui`, not by `make dev`).
VITE_DEV_PROXY ?= http://localhost:$(SERVER_PORT)

ENSURE_ENV = if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "Created .env from .env.example - review it before starting the server."; \
	fi

# ---------------------------------------------------------------------------
# Version and build settings
# ---------------------------------------------------------------------------
DIST_DIR ?= dist

TARGETOS ?= $(shell $(GO) env GOOS)
TARGETARCH ?= $(shell $(GO) env GOARCH)

BIN_SUFFIX :=
ifeq ($(TARGETOS),windows)
	BIN_SUFFIX := .exe
endif

VERSION ?= next
VERSION_NUMBER ?= 0.0.0
CI_COMMIT_SHA ?= $(shell git rev-parse HEAD 2>/dev/null)

# It's a tagged release.
ifneq ($(CI_COMMIT_TAG),)
	VERSION := $(CI_COMMIT_TAG:v%=%)
	VERSION_NUMBER := $(CI_COMMIT_TAG:v%=%)
else
	# Append the commit SHA to the "next" version.
	ifeq ($(VERSION),next)
		ifneq ($(strip $(CI_COMMIT_SHA)),)
			VERSION := next-$(shell echo "$(CI_COMMIT_SHA)" | cut -c -10)
		endif
	endif
	# Append the commit SHA to the release branch version.
	ifeq ($(shell echo "$(CI_COMMIT_BRANCH)" | cut -c -9),release/v)
		VERSION := $(shell echo "$(shell echo "$(CI_COMMIT_BRANCH)" | cut -c 10-)-$(shell echo "$(CI_COMMIT_SHA)" | cut -c -10)")
	endif
endif

TAGS ?=
LDFLAGS := -X github.com/PorKeat/LynxCI/version.Version=$(VERSION)

# Static linking is the norm for release builds, but it does not work with the
# CGO sqlite driver on macOS, so local macOS builds stay dynamic.
ifeq ($(shell uname -s),Darwin)
	STATIC_BUILD ?= false
else
	STATIC_BUILD ?= true
endif

ifeq ($(STATIC_BUILD),true)
	LDFLAGS := -s -w -extldflags "-static" $(LDFLAGS)
endif

CGO_ENABLED ?= 1 # only used to compile the server

HAS_GO = $(shell command -v $(GO) >/dev/null 2>&1 && echo GO || echo NOGO)
ifeq ($(HAS_GO),GO)
	CGO_CFLAGS ?= $(shell $(GO) env CGO_CFLAGS)
endif
CGO_CFLAGS ?=

# If the first argument is "in_docker"...
ifeq (in_docker,$(firstword $(MAKECMDGOALS)))
  # Use the rest as arguments for "in_docker".
  MAKE_ARGS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  # Ignore the next args.
  $(eval $(MAKE_ARGS):;@:)

  in_docker:
	@[ "1" -eq "$(shell $(DOCKER) image ls lynx-ci/make:local -a | wc -l)" ] && $(DOCKER) buildx build -f ./docker/Dockerfile.make -t lynx-ci/make:local --load . || echo reuse existing docker image
	@echo run in docker:
	@$(DOCKER) run -it \
		--user $(shell id -u):$(shell id -g) \
		-e VERSION="$(VERSION)" \
		-e CI_COMMIT_SHA="$(CI_COMMIT_SHA)" \
		-e TARGETOS="linux" \
		-e TARGETARCH="$(TARGETARCH)" \
		-e CGO_ENABLED="$(CGO_ENABLED)" \
		-v $(PWD):/build --rm lynx-ci/make:local make $(MAKE_ARGS)
else

# Proceed with a normal make.

.DEFAULT_GOAL := help

.PHONY: all help version setup env secrets doctor dev run server agent ui \
	build build-ui build-server build-agent build-cli build-tarball \
	test test-agent test-server test-cli test-server-datastore test-server-datastore-coverage test-ui test-lib test-e2e \
	lint lint-ui fuzz format generate generate-openapi generate-license-header ui-dependencies vendor check-xgo \
	install-golangci-lint install-gofumpt install-addlicense install-mockery install-protoc-gen-go install-tools \
	clean clean-all release release-frontend release-server release-server-xgo cross-compile-server release-agent release-cli release-checksums \
	bundle-prepare bundle-agent bundle-server bundle-cli bundle \
	docs-dependencies generate-docs build-docs spellcheck man man-cli man-agent man-server
.PHONY: all
all: help

##@ Getting started

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nLynxCI\n\nUsage:\n  make \033[36m<target>\033[0m\n\nStart locally:\n  make run\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-32s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

.PHONY: version
version: ## Print the current version
	@echo $(VERSION)

.PHONY: setup
setup: ## Install Go modules and web dependencies
	$(GO) mod download
	(cd web && $(PNPM) install --frozen-lockfile)
	@$(ENSURE_ENV)

.PHONY: env
env: ## Create .env from .env.example when it is missing
	@$(ENSURE_ENV)

.PHONY: secrets
secrets: env ## Generate local auth secrets in .env when they are missing
	@ensure_secret() { \
		key="$$1"; value="$$2"; \
		current=$$(grep -E "^$$key=" .env 2>/dev/null | tail -n 1 | cut -d= -f2-); \
		if [ -z "$$current" ] || [ "$$current" = "change-me-to-a-long-random-string" ]; then \
			if grep -qE "^$$key=" .env 2>/dev/null; then \
				awk -v key="$$key" -v value="$$value" 'BEGIN { done = 0 } index($$0, key "=") == 1 { print key "=" value; done = 1; next } { print } END { if (!done) print key "=" value }' .env > .env.tmp && mv .env.tmp .env; \
			else \
				printf '\n%s=%s\n' "$$key" "$$value" >> .env; \
			fi; \
			printf '  generated %s in .env\n' "$$key"; \
		fi; \
	}; \
	random_hex() { \
		openssl rand -hex 32 2>/dev/null || head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n'; \
	}; \
	ensure_secret LYNXCI_AGENT_SECRET "$$(random_hex)"; \
	ensure_secret LYNXCI_GRPC_SECRET "$$(random_hex)"

.PHONY: doctor
doctor: ## Check the toolchain, Docker, ports, and .env
	@printf '\nChecking the local environment...\n'
	@missing=0; \
	printf '  %-8s ' 'go'; \
	if command -v $(GO) >/dev/null 2>&1; then \
		printf '%s\n' "$$($(GO) version | awk '{print $$3}')"; \
	else \
		printf '%s\n' 'missing (install Go 1.27+)'; missing=1; \
	fi; \
	printf '  %-8s ' 'node'; \
	if command -v node >/dev/null 2>&1; then \
		printf '%s' "$$(node --version)"; \
		if node -e 'const major = Number(process.versions.node.split(".")[0]); process.exit(major >= 24 ? 0 : 1)' >/dev/null 2>&1; then \
			printf '\n'; \
		else \
			printf ' (project expects >= 24)\n'; \
		fi; \
	else \
		printf '%s\n' 'missing (install Node.js 24+)'; missing=1; \
	fi; \
	printf '  %-8s ' 'pnpm'; \
	if command -v $(PNPM) >/dev/null 2>&1; then \
		printf '%s' "$$($(PNPM) --version)"; \
		if [ "$$($(PNPM) --version | cut -d. -f1)" -ge 12 ] 2>/dev/null; then \
			printf '\n'; \
		else \
			printf ' (project expects >= 12; run: corepack enable)\n'; \
		fi; \
	else \
		printf '%s\n' 'missing (run: corepack enable)'; missing=1; \
	fi; \
	printf '  %-8s ' 'docker'; \
	if command -v $(DOCKER) >/dev/null 2>&1 && $(DOCKER) info >/dev/null 2>&1; then \
		printf '%s\n' 'running'; \
	else \
		printf '%s\n' 'not running (the agent needs it to execute pipelines)'; \
	fi; \
	printf '  %-8s ' '.env'; \
	if [ -f .env ]; then printf '%s\n' 'found'; else printf '%s\n' 'missing (run: make setup)'; fi; \
	if command -v lsof >/dev/null 2>&1; then \
		for port in $(SERVER_PORT) $(UI_PORT) $(GRPC_PORT) $(FORGE_PORT); do \
			if lsof -nP -iTCP:$$port -sTCP:LISTEN >/dev/null 2>&1; then \
				printf '  %-8s port %s is already in use\n' '' "$$port"; \
			fi; \
		done; \
	fi; \
	printf '\n'; \
	if [ $$missing -ne 0 ]; then \
		printf 'Install the missing tools above, then run this target again.\n\n'; \
		exit 1; \
	fi

##@ Run locally

.PHONY: run
run: setup secrets ## One-shot: install dependencies, generate secrets, and run everything
	@$(MAKE) --no-print-directory dev

.PHONY: dev
dev: env doctor ui-dependencies web/dist/index.html ## Run server and UI (plus the agent when Docker is running)
	@printf '\n\033[1mLynxCI development mode\033[0m\n'
	@printf '  UI (live reload): http://localhost:%s\n' '$(SERVER_PORT)'
	@printf '  API:              http://localhost:%s/api\n' '$(SERVER_PORT)'
	@printf '  Vite:             http://localhost:%s\n' '$(UI_PORT)'
	@printf '  gRPC (agent):     localhost:%s\n\n' '$(GRPC_PORT)'
	@pids=''; \
	cleanup() { \
		trap - INT TERM HUP EXIT; \
		kill $$pids 2>/dev/null || true; \
		wait $$pids 2>/dev/null || true; \
	}; \
	trap cleanup INT TERM HUP EXIT; \
	( export LYNXCI_DEV_WWW_PROXY=$(DEV_PROXY); exec $(GO) run ./cmd/server ) & pids="$$pids $$!"; \
	if command -v $(DOCKER) >/dev/null 2>&1 && $(DOCKER) info >/dev/null 2>&1; then \
		( exec $(GO) run ./cmd/agent ) & pids="$$pids $$!"; \
	else \
		printf '  Docker is not running - starting without the agent.\n\n'; \
	fi; \
	( cd web && exec $(PNPM) start ) & pids="$$pids $$!"; \
	wait || true

.PHONY: server
server: env web/dist/index.html ## Run the server only (:8000, serves web/dist)
	$(GO) run ./cmd/server

.PHONY: agent
agent: env ## Run the agent only
	$(GO) run ./cmd/agent

.PHONY: ui
ui: ui-dependencies ## Run the Vite dev server only (:8010)
	cd web && VITE_DEV_PROXY=$(VITE_DEV_PROXY) $(PNPM) start

# `go:embed` needs web/dist to exist even when the UI is served by Vite.
# This placeholder is only created when there is no build yet.
web/dist/index.html:
	@mkdir -p web/dist
	@printf '%s\n' '<!doctype html><html><head><meta charset="utf-8"><title>LynxCI</title></head><body><p>Frontend not built. Run <code>make build-ui</code>.</p></body></html>' > $@

##@ Build

.PHONY: build
build: build-ui build-server build-agent build-cli ## Build the UI and all Go binaries into dist/

.PHONY: build-ui
build-ui: ## Build the web UI into web/dist
	(cd web && $(PNPM) install --frozen-lockfile && $(PNPM) build)

.PHONY: build-server
build-server: build-ui ## Build the server (embeds web/dist)
	CGO_ENABLED=$(CGO_ENABLED) GOOS=$(TARGETOS) GOARCH=$(TARGETARCH) $(GO) build -tags '$(TAGS)' -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/lynx-ci-server$(BIN_SUFFIX) github.com/PorKeat/LynxCI/cmd/server

.PHONY: build-agent
build-agent: ## Build the agent
	CGO_ENABLED=0 GOOS=$(TARGETOS) GOARCH=$(TARGETARCH) $(GO) build -tags '$(TAGS)' -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/lynx-ci-agent$(BIN_SUFFIX) github.com/PorKeat/LynxCI/cmd/agent

.PHONY: build-cli
build-cli: ## Build the CLI
	CGO_ENABLED=0 GOOS=$(TARGETOS) GOARCH=$(TARGETARCH) $(GO) build -tags '$(TAGS)' -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/lynx-ci-cli$(BIN_SUFFIX) github.com/PorKeat/LynxCI/cmd/cli

build-tarball: ## Create a source tarball in dist/
	mkdir -p $(DIST_DIR) && tar chzvf $(DIST_DIR)/lynx-ci-src.tar.gz \
	  --exclude="*.exe" \
	  --exclude="./.pnpm-store" \
	  --exclude="node_modules" \
	  --exclude="./dist" \
	  --exclude="./data" \
	  --exclude="./build" \
	  --exclude="./.git" \
	  .

##@ Test and lint

.PHONY: test
test: test-agent test-server test-server-datastore test-cli test-lib test-e2e ## Run all Go tests

test-agent: ## Test agent code
	$(GO) test -race -cover -coverpkg=./... -coverprofile agent-coverage.out -timeout 60s -tags 'test $(TAGS)' github.com/PorKeat/LynxCI/cmd/agent github.com/PorKeat/LynxCI/agent/...

test-server: ## Test server code
	$(GO) test -race -cover -coverpkg=./... -coverprofile server-coverage.out -timeout 60s -tags 'test $(TAGS)' github.com/PorKeat/LynxCI/cmd/server $(shell $(GO) list github.com/PorKeat/LynxCI/server/... | grep -v '/store')

test-cli: ## Test CLI code
	$(GO) test -race -cover -coverpkg=./... -coverprofile cli-coverage.out -timeout 60s -tags 'test $(TAGS)' github.com/PorKeat/LynxCI/cmd/cli github.com/PorKeat/LynxCI/cli/...

# Migration tests reset the shared database, so datastore packages must run serially.
test-server-datastore: ## Test the server datastore
	$(GO) test -p 1 -timeout 300s -tags 'test $(TAGS)' -run TestMigrate github.com/PorKeat/LynxCI/server/store/...
	$(GO) test -p 1 -race -timeout 300s -tags 'test $(TAGS)' -skip TestMigrate github.com/PorKeat/LynxCI/server/store/...

test-server-datastore-coverage: ## Test the server datastore with coverage
	$(GO) test -race -cover -coverpkg=./... -coverprofile datastore-coverage.out -timeout 300s -tags 'test $(TAGS)' github.com/PorKeat/LynxCI/server/store/...

test-ui: ui-dependencies ## Test and check the web UI
	(cd web && $(PNPM) run lint)
	(cd web && $(PNPM) run format:check)
	(cd web && $(PNPM) run typecheck)
	(cd web && $(PNPM) exec vitest run)

test-lib: ## Test shared library code
	$(GO) test -race -cover -coverpkg=./... -coverprofile coverage.out -timeout 60s -tags 'test $(TAGS)' $(shell $(GO) list ./... | grep -v '/cmd\|/agent\|/cli\|/server')

test-e2e: ## Run the end-to-end tests
	$(GO) test -race -cover -coverpkg=./... -coverprofile e2e-coverage.out -timeout 60s -tags 'test $(TAGS)' ./e2e/...

.PHONY: lint
lint: ## Lint Go code
	@echo "Running golangci-lint"
	@if command -v golangci-lint >/dev/null 2>&1; then \
		golangci-lint run; \
	else \
		$(GO) run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VERSION) run; \
	fi

lint-ui: ui-dependencies ## Lint the web UI
	(cd web && $(PNPM) run lint --quiet)

FUZZ_TIME ?= 30s

fuzz: ## Fuzz all targets for FUZZ_TIME (default 30s) each
	@for pkg in $$(grep -rl --include='fuzz_test.go' 'func Fuzz' . | xargs -n1 dirname | sort -u); do \
		for target in $$(grep -h -o 'func Fuzz[A-Za-z0-9_]*' $$pkg/fuzz_test.go | cut -d' ' -f2); do \
			echo "fuzzing $$pkg $$target"; \
			$(GO) test -tags 'test $(TAGS)' -run 'XXX_NONE' -fuzz "^$$target"'$$' -fuzztime $(FUZZ_TIME) "./$$pkg" || exit 1; \
		done; \
	done

##@ Code generation and tools

format: ## Format Go code with gofumpt
	@if command -v gofumpt >/dev/null 2>&1; then \
		gofumpt -extra -w .; \
	else \
		$(GO) run mvdan.cc/gofumpt@$(GOFUMPT_VERSION) -extra -w .; \
	fi

.PHONY: generate
generate: generate-openapi ## Run all code generation
	@if command -v mockery >/dev/null 2>&1; then \
		mockery; \
	else \
		$(GO) run github.com/vektra/mockery/v3@latest; \
	fi
	CGO_ENABLED=0 $(GO) generate ./...

generate-openapi: ## Generate the OpenAPI spec
	CGO_ENABLED=0 $(GO) generate cmd/server/openapi.go

generate-license-header: ## Add license headers to Go files
	@if command -v addlicense >/dev/null 2>&1; then \
		addlicense -c "LynxCI Authors" -l apache -ignore "vendor/**" -ignore cmd/server/openapi/docs.go **/*.go; \
	else \
		$(GO) run github.com/google/addlicense@latest -c "LynxCI Authors" -l apache -ignore "vendor/**" -ignore cmd/server/openapi/docs.go **/*.go; \
	fi

ui-dependencies: ## Install web dependencies
	(cd web && $(PNPM) install --frozen-lockfile)

.PHONY: vendor
vendor: ## Update the vendor directory
	$(GO) mod tidy
	$(GO) mod vendor

check-xgo: ## Install xgo when it is missing
	@if ! command -v xgo >/dev/null 2>&1; then \
		$(GO) install src.techknowlogick.com/xgo@latest; \
	fi

install-golangci-lint:
	$(GO) install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VERSION)

install-gofumpt:
	$(GO) install mvdan.cc/gofumpt@$(GOFUMPT_VERSION)

install-addlicense:
	$(GO) install github.com/google/addlicense@latest

install-mockery:
	$(GO) install github.com/vektra/mockery/v3@latest

install-protoc-gen-go:
	@if ! command -v protoc-gen-go >/dev/null 2>&1; then \
		$(GO) install google.golang.org/protobuf/cmd/protoc-gen-go@latest; \
	fi
	@if ! command -v protoc-gen-go-grpc >/dev/null 2>&1; then \
		$(GO) install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest; \
	fi

.PHONY: install-tools
install-tools: install-golangci-lint install-gofumpt install-addlicense install-mockery install-protoc-gen-go ## Install development tools

##@ Cleanup

.PHONY: clean
clean: ## Remove build artifacts and the local make image
	$(GO) clean -i ./...
	rm -rf build
	@if ! command -v $(DOCKER) >/dev/null 2>&1; then \
		echo "docker not installed, skipping image cleanup"; \
	elif [ -n "$$($(DOCKER) image ls -q lynx-ci/make:local 2>/dev/null)" ]; then \
		$(DOCKER) image rm lynx-ci/make:local; \
	else \
		echo "no docker image to clean"; \
	fi

.PHONY: clean-all
clean-all: clean ## Remove all generated artifacts, including node_modules
	rm -rf $(DIST_DIR) web/node_modules docs/build docs/node_modules
	rm -rf web/dist
	mkdir -p web/dist
	touch web/dist/.gitkeep
	rm -rf docs/docs/40-cli/90-reference.md docs/openapi.json

##@ Release

.PHONY: release
release: release-frontend release-server release-agent release-cli ## Release all binaries

.PHONY: release-frontend
release-frontend: build-ui ## Build the frontend for release

release-server: ## Create server binaries for release
	GOOS=$(TARGETOS) GOARCH=$(TARGETARCH) CGO_ENABLED=$(CGO_ENABLED) $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH)/lynx-ci-server$(BIN_SUFFIX) github.com/PorKeat/LynxCI/cmd/server
	if [ "$(BIN_SUFFIX)" = ".exe" ]; then \
		zip -j $(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH).zip $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH)/lynx-ci-server.exe; \
	else \
		tar -cvzf $(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH).tar.gz -C $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH) lynx-ci-server$(BIN_SUFFIX); \
	fi

cross-compile-server: ## Cross compile the server (uses PLATFORMS)
	$(foreach platform,$(subst ;, ,$(PLATFORMS)),\
		TARGETOS=$(firstword $(subst |, ,$(platform))) \
		TARGETARCH_XGO=$(subst arm64/v8,arm64,$(subst arm/v7,arm-7,$(word 2,$(subst |, ,$(platform))))) \
		TARGETARCH_BUILDX=$(subst arm64/v8,arm64,$(subst arm/v7,arm,$(word 2,$(subst |, ,$(platform))))) \
		$(MAKE) release-server-xgo || exit 1; \
	)
	tree $(DIST_DIR)

release-server-xgo: check-xgo
	@echo "Building for:"
	@echo "os:$(TARGETOS)"
	@echo "arch orgi:$(TARGETARCH)"
	@echo "arch (xgo):$(TARGETARCH_XGO)"
	@echo "arch (buildx):$(TARGETARCH_BUILDX)"
	# build via xgo
	CGO_CFLAGS="$(CGO_CFLAGS)" xgo -go $(XGO_VERSION) -dest $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX) -tags 'netgo osusergo grpcnotrace $(TAGS)' -ldflags '-linkmode external $(LDFLAGS)' -targets '$(TARGETOS)/$(TARGETARCH_XGO)' -out lynx-ci-server -pkg cmd/server .
	# move binary into subfolder depending on target os and arch
	@if [ "$${XGO_IN_XGO:-0}" -eq "1" ]; then \
		echo "inside xgo image"; \
		mkdir -p $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX); \
		mv -vf /build/lynx-ci-server* $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX)/lynx-ci-server$(BIN_SUFFIX); \
	else \
		echo "outside xgo image"; \
		[ -f "$(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX)/lynx-ci-server$(BIN_SUFFIX)" ] && rm -v $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX)/lynx-ci-server$(BIN_SUFFIX); \
		mv -v $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_XGO)/lynx-ci-server* $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX)/lynx-ci-server$(BIN_SUFFIX); \
	fi
	# if enabled package it in an archive
	@if [ "$${ARCHIVE_IT:-0}" -eq "1" ]; then \
		if [ "$(BIN_SUFFIX)" = ".exe" ]; then \
			rm -f $(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH_BUILDX).zip; \
			zip -j $(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH_BUILDX).zip $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX)/lynx-ci-server.exe; \
		else \
			tar -cvzf $(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH_BUILDX).tar.gz -C $(DIST_DIR)/server/$(TARGETOS)_$(TARGETARCH_BUILDX) lynx-ci-server$(BIN_SUFFIX); \
		fi; \
	else \
		echo "skip creating '$(DIST_DIR)/lynx-ci-server_$(TARGETOS)_$(TARGETARCH_BUILDX).tar.gz'"; \
	fi

release-agent: ## Create agent binaries for release
	GOOS=linux GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/linux_amd64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=linux GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/linux_arm64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=linux GOARCH=riscv64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/linux_riscv64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=linux GOARCH=arm CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/linux_arm/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=windows GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/windows_amd64/lynx-ci-agent.exe github.com/PorKeat/LynxCI/cmd/agent
	GOOS=darwin GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/darwin_amd64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=darwin GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/darwin_arm64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=freebsd GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/freebsd_amd64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=freebsd GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/freebsd_arm64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=openbsd GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/openbsd_amd64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	GOOS=openbsd GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -tags 'grpcnotrace $(TAGS)' -o $(DIST_DIR)/agent/openbsd_arm64/lynx-ci-agent github.com/PorKeat/LynxCI/cmd/agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_linux_amd64.tar.gz -C $(DIST_DIR)/agent/linux_amd64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_linux_arm64.tar.gz -C $(DIST_DIR)/agent/linux_arm64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_linux_riscv64.tar.gz -C $(DIST_DIR)/agent/linux_riscv64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_linux_arm.tar.gz -C $(DIST_DIR)/agent/linux_arm lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_darwin_amd64.tar.gz -C $(DIST_DIR)/agent/darwin_amd64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_darwin_arm64.tar.gz -C $(DIST_DIR)/agent/darwin_arm64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_freebsd_amd64.tar.gz -C $(DIST_DIR)/agent/freebsd_amd64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_freebsd_arm64.tar.gz -C $(DIST_DIR)/agent/freebsd_arm64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_openbsd_amd64.tar.gz -C $(DIST_DIR)/agent/openbsd_amd64 lynx-ci-agent
	tar -cvzf $(DIST_DIR)/lynx-ci-agent_openbsd_arm64.tar.gz -C $(DIST_DIR)/agent/openbsd_arm64 lynx-ci-agent
	rm -f $(DIST_DIR)/lynx-ci-agent_windows_amd64.zip
	zip -j $(DIST_DIR)/lynx-ci-agent_windows_amd64.zip $(DIST_DIR)/agent/windows_amd64/lynx-ci-agent.exe

release-cli: ## Create CLI binaries for release
	GOOS=linux GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/linux_amd64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=linux GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/linux_arm64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=linux GOARCH=riscv64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/linux_riscv64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=linux GOARCH=arm CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/linux_arm/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=windows GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/windows_amd64/lynx-ci-cli.exe github.com/PorKeat/LynxCI/cmd/cli
	GOOS=darwin GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/darwin_amd64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=darwin GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/darwin_arm64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=freebsd GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/freebsd_amd64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=freebsd GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/freebsd_arm64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=openbsd GOARCH=amd64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/openbsd_amd64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	GOOS=openbsd GOARCH=arm64 CGO_ENABLED=0 $(GO) build -ldflags '$(LDFLAGS)' -o $(DIST_DIR)/cli/openbsd_arm64/lynx-ci-cli github.com/PorKeat/LynxCI/cmd/cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_linux_amd64.tar.gz -C $(DIST_DIR)/cli/linux_amd64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_linux_arm64.tar.gz -C $(DIST_DIR)/cli/linux_arm64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_linux_riscv64.tar.gz -C $(DIST_DIR)/cli/linux_riscv64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_linux_arm.tar.gz -C $(DIST_DIR)/cli/linux_arm lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_darwin_amd64.tar.gz -C $(DIST_DIR)/cli/darwin_amd64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_darwin_arm64.tar.gz -C $(DIST_DIR)/cli/darwin_arm64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_freebsd_amd64.tar.gz -C $(DIST_DIR)/cli/freebsd_amd64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_freebsd_arm64.tar.gz -C $(DIST_DIR)/cli/freebsd_arm64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_openbsd_amd64.tar.gz -C $(DIST_DIR)/cli/openbsd_amd64 lynx-ci-cli
	tar -cvzf $(DIST_DIR)/lynx-ci-cli_openbsd_arm64.tar.gz -C $(DIST_DIR)/cli/openbsd_arm64 lynx-ci-cli
	rm -f $(DIST_DIR)/lynx-ci-cli_windows_amd64.zip
	zip -j $(DIST_DIR)/lynx-ci-cli_windows_amd64.zip $(DIST_DIR)/cli/windows_amd64/lynx-ci-cli.exe

release-checksums: ## Create checksums for all release files
	(cd $(DIST_DIR) && \
		if command -v sha256sum >/dev/null 2>&1; then \
			sha256sum *.* > checksums.txt; \
		else \
			shasum -a 256 *.* > checksums.txt; \
		fi)

bundle-prepare:
	CGO_ENABLED=0 $(GO) install github.com/goreleaser/nfpm/v2/cmd/nfpm@v2.45.0

bundle-agent: bundle-prepare
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/agent.yaml --target $(DIST_DIR) --packager deb
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/agent.yaml --target $(DIST_DIR) --packager rpm

bundle-server: bundle-prepare
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/server.yaml --target $(DIST_DIR) --packager deb
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/server.yaml --target $(DIST_DIR) --packager rpm

bundle-cli: bundle-prepare
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/cli.yaml --target $(DIST_DIR) --packager deb
	VERSION_NUMBER=$(VERSION_NUMBER) nfpm package --config ./nfpm/cli.yaml --target $(DIST_DIR) --packager rpm

.PHONY: bundle
bundle: bundle-agent bundle-server bundle-cli ## Create all release bundles

##@ Documentation

.PHONY: docs-dependencies
docs-dependencies: ## Install docs dependencies
	(cd docs && $(PNPM) install --frozen-lockfile)

.PHONY: generate-docs
generate-docs: ## Generate the CLI and API docs
	CGO_ENABLED=0 $(GO) generate cmd/cli/app.go
	CGO_ENABLED=0 $(GO) generate cmd/server/openapi.go

.PHONY: build-docs
build-docs: generate-docs docs-dependencies ## Build the documentation site
	(cd docs && $(PNPM) build)

.PHONY: spellcheck
spellcheck: ## Run the spellchecker
	pnpx cspell lint --no-progress --gitignore '{**,.*}/{*,.*}'
	tree --gitignore \
	  -I 012_columns_rename_procs_to_steps.go \
	  -I versioned_docs -I '*opensource.svg' | \
	  pnpx cspell lint --no-progress stdin

##@ Man pages

.PHONY: man
man: man-cli man-agent man-server ## Generate all man pages

.PHONY: man-cli
man-cli: ## Generate the CLI man page
	mkdir -p dist/ && CGO_ENABLED=0 $(GO) run -tags man cmd/cli/man.go cmd/cli/app.go > dist/lynx-ci-cli.man.1 && gzip -9 -f dist/lynx-ci-cli.man.1

.PHONY: man-agent
man-agent: ## Generate the agent man page
	mkdir -p dist/ && CGO_ENABLED=0 $(GO) run -tags man cmd/agent/man.go > dist/lynx-ci-agent.man.1 && gzip -9 -f dist/lynx-ci-agent.man.1

.PHONY: man-server
man-server: ## Generate the server man page
	mkdir -p dist/ && CGO_ENABLED=0 $(GO) run -tags man github.com/PorKeat/LynxCI/cmd/server > dist/lynx-ci-server.man.1 && gzip -9 -f dist/lynx-ci-server.man.1

endif
