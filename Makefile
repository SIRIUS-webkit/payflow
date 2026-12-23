.PHONY: help api web fmt lint

help:
	@echo "PayFlow developer commands"
	@echo "  make api    Run the Go API process"
	@echo "  make web    Run the React dashboard"
	@echo "  make fmt    Format Go source files"
	@echo "  make lint   Run Go vet and frontend lint"

api:
	go run ./cmd/api

web:
	cd web && pnpm dev

fmt:
	gofmt -w cmd

lint:
	go vet ./...
	cd web && pnpm lint
