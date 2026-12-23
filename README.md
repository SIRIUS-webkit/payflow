# PayFlow

PayFlow is a learning project for a simulated payment platform. It is not a real payment processor. Use synthetic data only.

## Prerequisites

- Go 1.27+
- Node.js 22+
- pnpm 12+

Optional: GNU Make, if you want to use the Makefile targets.

## Setup

```bash
git clone <repo-url>
cd payflow
cd web
pnpm install
cd ..
```

## Run locally

Use two terminals.

API:

```bash
go run ./cmd/api
```

Dashboard:

```bash
cd web
pnpm dev
```

Then open http://localhost:5173/.

If Make is installed:

```bash
make help
make api
make web
```

## Check formatting and lint

```bash
gofmt -w cmd
go vet ./...
cd web
pnpm lint
```

Or:

```bash
make fmt
make lint
```
