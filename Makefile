include deploy/deploy.mk

LOCAL_BIN:=$(CURDIR)/bin
BUILD_ENVPARMS:=CGO_ENABLED=0
UNAME_S:=$(shell uname -s)

GOFMT = gofmt

GOIMPORTS = $(LOCAL_BIN)/goimports
$(LOCAL_BIN)/goimports: REPOSITORY=golang.org/x/tools/cmd/goimports

PKGS=$(shell go list -f '{{.Dir}}' ./... | grep -v /vendor/ | grep -v '/api/')

$(LOCAL_BIN):
	@mkdir -p $@
$(LOCAL_BIN)/%:
	$Q tmp=$$(mktemp -d); \
		(GOPATH=$$tmp GO111MODULE=on go get $(REPOSITORY) && cp $$tmp/bin/* $(LOCAL_BIN)/.) || ret=$$?; \
		rm -rf $$tmp ; exit $$ret

fmt: $(LOCAL_BIN) | $(GOIMPORTS)
	$(GOFMT) -l -w $(PKGS)
	$(GOIMPORTS) -l -w -local 'github.com/procraft/redbus' $(PKGS)

gen:
	GOBIN=$(LOCAL_BIN) go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
	GOBIN=$(LOCAL_BIN) go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
	protoc \
		--plugin=protoc-gen-go=$(LOCAL_BIN)/protoc-gen-go \
		--plugin=protoc-gen-go-grpc=$(LOCAL_BIN)/protoc-gen-go-grpc \
		--go_out=api/golang/pb \
		--go_opt=paths=source_relative \
		--go-grpc_out=api/golang/pb \
		--go-grpc_opt=paths=source_relative,require_unimplemented_servers=false \
		--proto_path=api \
		api/*.proto
	protoc \
		--plugin=protoc-gen-go=$(LOCAL_BIN)/protoc-gen-go \
		--plugin=protoc-gen-go-grpc=$(LOCAL_BIN)/protoc-gen-go-grpc \
		--go_out=. \
		--go_opt=module=github.com/procraft/redbus \
		--go-grpc_out=. \
		--go-grpc_opt=module=github.com/procraft/redbus,require_unimplemented_servers=false \
		internal/api/admincontrol/admincontrol.proto

build: build-redbus build-redbus-admin

build-redbus:
	$(BUILD_ENVPARMS) go build $(BUILD_ARGS) -ldflags="$(BUILD_LDFLAGS)" -o $(LOCAL_BIN)/redbus ./cmd/redbus/main.go

build-redbus-admin:
	$(BUILD_ENVPARMS) go build $(BUILD_ARGS) -ldflags="$(BUILD_LDFLAGS)" -o $(LOCAL_BIN)/redbus-admin ./cmd/redbus-admin/main.go

build-example:
	$(BUILD_ENVPARMS) go build $(BUILD_ARGS) -ldflags="$(BUILD_LDFLAGS)" -o $(LOCAL_BIN)/consumer ./example/golang/consumer/consumer.go
	$(BUILD_ENVPARMS) go build $(BUILD_ARGS) -ldflags="$(BUILD_LDFLAGS)" -o $(LOCAL_BIN)/producer ./example/golang/producer/producer.go

build-all: build build-example

export-env:
	export $(shell sed 's/=.*//' .env)

agent-adapters:
	.agents/scripts/sync-agent-adapters.sh

agent-adapters-check:
	.agents/scripts/sync-agent-adapters.sh --check

.PHONY: readme-index readme-index-check readme-index-hook readme-lint readme-lint-baseline hooks
readme-index:
	bash .agents/scripts/readme-ai-index.sh

readme-index-check:
	bash .agents/scripts/readme-ai-index.sh --check

readme-index-hook:
	bash .agents/scripts/readme-ai-index.sh --hook

readme-lint:
	bash .agents/scripts/readme-ai-index.sh --lint

readme-lint-baseline:
	bash .agents/scripts/readme-ai-index.sh --lint-baseline

hooks:
	@current="$$(git config --local --get core.hooksPath || true)"; \
		if [ -n "$$current" ] && [ "$$current" != ".agents/git-hooks" ]; then \
			echo "Refusing to replace existing core.hooksPath=$$current" >&2; exit 1; \
		fi
	git config --local core.hooksPath .agents/git-hooks
	chmod +x .agents/git-hooks/*

scala-proto-compile:
	cd api/scala/redbus && sbt --batch +compile
	cd example/scala && sbt --batch clean compile

scala-proto-publish: scala-proto-compile
	cd api/scala/redbus && sbt --batch +publish

.PHONY: scala-proto-compile scala-proto-publish
