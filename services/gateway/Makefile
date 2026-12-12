.PHONY: build test fmt lint

build:
	go build -o bin/gateway ./cmd/

fmt:
	go fmt ./...

test:
	go test ./...

lint:
	golangci-lint run --timeout 5m