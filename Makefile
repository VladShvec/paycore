.PHONY: build test fmt lint build-gateway build-ledger

#MODULES := contracts platform services/gateway services/ledger
MODULES := services/gateway services/ledger

build:
	@for d in services/*/; do \
		name="$${d%/}"; \
		name="$${name##*/}"; \
		if [ -d "$$d/cmd" ]; then \
			mkdir -p "$$d/bin" && \
			(cd "$$d/cmd" && go build -o "../bin/$$name" .) || exit 1; \
		fi; \
	done

test:
	@for m in $(MODULES); do \
		(cd "$$m" && go test ./...) || exit 1; \
	done

fmt:
	@for m in $(MODULES); do \
		(cd "$$m" && go fmt ./...) || exit 1; \
	done

lint:
	@for m in $(MODULES); do \
		(cd "$$m" && golangci-lint run --timeout 5m) || exit 1; \
	done

build-gateway:
	@mkdir -p services/gateway/bin && \
	(cd services/gateway/cmd && go build -o "../bin/gateway" .) || exit 1

build-ledger:
	@mkdir -p services/ledger/bin && \
	(cd services/ledger/cmd && go build -o "../bin/ledger" .)