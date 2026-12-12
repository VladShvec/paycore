.PHONY: build test fmt lint

build:
	go build -o bin/ledger ./cmd/

fmt:
	go fmt ./...

test:
	go test ./...

lint:
	golangci-lint run --timeout 5m