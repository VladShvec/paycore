.PHONY: build test fmt lint clean

build:
	go build -o bin/ledger-server ./cmd/server

test:
	go test ./...

fmt:
	go fmt ./...

lint:
	golangci-lint run --timeout 5m

clean:
	rm -rf bin