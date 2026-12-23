# PayFlow --- Senior-Engineer-Guided Build Plan

> **Project:** PayFlow --- Distributed Payment Processing & Ledger
> Platform\
> **Role:** Solo mid-level engineer building the code; AI/Cursor acts as
> a senior engineering reviewer and mentor\
> **Planning horizon:** 6--8 weeks (42--56 calendar days)\
> **Planning style:** Day-by-day guide, milestone-driven execution. The
> calendar is a suggested sequence, not a deadline or a gate. Finish
> work early when quality gates pass; spend longer when they do not.

------------------------------------------------------------------------

## 0. How to use this document

This file is the project's source of truth for scope, milestones,
engineering decisions, acceptance criteria, and progress.

1.  Open the repository in Cursor.
2.  Keep this file at `docs/BUILD_PLAN.md`.
3.  Before starting a task, ask Cursor to read this file and review the
    relevant code before proposing changes.
4.  Implement the code yourself. Use Cursor to explain concepts,
    challenge design choices, review diffs, identify risks, and suggest
    tests.
5.  Do not ask Cursor to generate the entire application or large
    features in one shot.
6.  Update the checkboxes and progress log as work is completed.
7.  If work finishes faster or slower than the suggested day, update the
    actual progress. Do not force the calendar.
8.  Do not mark a task complete because code exists. Mark it complete
    only when its acceptance criteria are demonstrated.

### Working agreement: engineer owns implementation

-   You make the design and implementation decisions.
-   Cursor behaves like a thoughtful senior engineer: asks clarifying
    questions, reviews trade-offs, identifies edge cases, and explains
    why.
-   Cursor should not silently rewrite architecture or make broad
    changes without explaining them.
-   Prefer small, reviewable changes.
-   Ask for one focused review at a time: design, code, tests, security,
    or performance.
-   Keep a decision log for meaningful trade-offs.
-   If you do not understand a suggested change, ask for an explanation
    and a smaller example before accepting it.

### Suggested daily loop

1.  **Plan (5--10 min):** Pick one task and define the observable
    outcome.
2.  **Understand (10--20 min):** Read relevant code/docs and agree on a
    design.
3.  **Implement:** Write the code yourself in small steps.
4.  **Test:** Add or run tests for normal and failure cases.
5.  **Review:** Ask Cursor to review the diff as a senior engineer.
6.  **Verify:** Run the relevant tests, inspect logs, and manually
    exercise the flow.
7.  **Record:** Update this file with completed work, decisions,
    blockers, and next task.

A day can take more than one session. A milestone can span several days.
The quality gates matter more than the dates.

------------------------------------------------------------------------

# 1. Product definition

## 1.1 What we are building

PayFlow is a portfolio-grade, simulated payment infrastructure platform.
A merchant can create payments through an API, observe asynchronous
processing, inspect transaction and ledger history, issue refunds,
receive signed webhooks, and reconcile internal transactions against
simulated provider settlement files.

It is **not** a real payment processor. Use a simulated provider and
synthetic data only. Do not collect, process, or store real card
numbers, CVVs, bank credentials, or real customer payment credentials.

## 1.2 Target users

-   **Merchant developer:** integrates with PayFlow using an API key and
    idempotency key.
-   **Merchant operator:** reviews payments, refunds, and webhook
    deliveries.
-   **Finance operator:** inspects ledger entries and reconciliation
    differences.
-   **Platform operator:** monitors workers, queues, retries, and system
    health.

## 1.3 Core user journeys

1.  A merchant signs in to the dashboard.
2.  The merchant creates or views an API key.
3.  The merchant submits a payment request with an idempotency key.
4.  PayFlow creates the payment and records an outbox event atomically.
5.  A worker processes the payment through the simulated provider.
6.  The payment reaches a valid terminal state.
7.  Financially relevant operations create balanced ledger postings.
8.  A webhook worker delivers a signed event to a merchant endpoint.
9.  The merchant operator can inspect attempts and replay failed
    delivery.
10. A finance operator uploads a synthetic settlement file and sees
    matched and unmatched records.

## 1.4 Explicit non-goals

Do not build these in the initial 6--8 week scope:

-   Real card or bank integrations.
-   Real money movement or custody.
-   PCI card-data handling.
-   Kubernetes or multi-cloud deployment.
-   A custom message broker.
-   Machine-learning fraud detection.
-   Blockchain or cryptocurrency features.
-   Many independently deployed microservices.
-   Complex billing/subscription management.

------------------------------------------------------------------------

# 2. Scope and priority

## P0 --- Must ship

-   Go API with clear domain boundaries.
-   React + TypeScript dashboard.
-   Merchant authentication and API key authentication.
-   Merchant-level authorization and tenant isolation.
-   Payment state machine.
-   Simulated payment provider.
-   Idempotent payment creation.
-   PostgreSQL persistence and migrations.
-   Double-entry ledger with balanced postings.
-   Transactional outbox.
-   Redpanda/Kafka-compatible event transport.
-   Idempotent payment worker and recovery strategy.
-   Signed webhook delivery with retries.
-   Refunds with over-refund protection.
-   Automated unit and integration tests.
-   Docker Compose local environment.
-   CI pipeline and useful README.

## P1 --- Important if time allows

-   Reconciliation from synthetic settlement CSV.
-   Admin operations page.
-   Failure simulation controls.
-   OpenTelemetry traces and Prometheus metrics.
-   Grafana dashboards.
-   k6 load test report.
-   End-to-end Playwright tests.
-   Public demo deployment.

## P2 --- Defer

-   Multi-region architecture.
-   Kubernetes.
-   Advanced role/permission editor.
-   Complex settlement scheduling.
-   Fraud scoring.
-   Multiple real provider integrations.
-   Sophisticated analytics warehouse.

**Scope rule:** P0 correctness beats P1 breadth. Do not start P1 work
while a P0 financial invariant or recovery path is broken.

------------------------------------------------------------------------

# 3. Architecture and engineering principles

## 3.1 Initial architecture

Start with a **modular Go application plus separate worker processes**,
not a fleet of microservices.

-   `api`: HTTP server and application use cases.
-   `payment-worker`: consumes payment-processing events.
-   `webhook-worker`: delivers merchant webhooks.
-   `outbox-publisher`: publishes committed outbox events.
-   `reconciliation-worker`: processes settlement files when that
    milestone is reached.

Use one PostgreSQL database initially, with clear domain ownership and
transaction boundaries. Use Redpanda for asynchronous messaging and
Redis only for suitable ephemeral concerns such as rate limiting or
caching. PostgreSQL remains the source of truth for financial state.

## 3.2 Suggested repository structure

``` text
payflow/
├── cmd/
│   ├── api/
│   ├── outbox-publisher/
│   ├── payment-worker/
│   ├── webhook-worker/
│   └── reconciliation-worker/
├── internal/
│   ├── auth/
│   ├── merchant/
│   ├── payment/
│   ├── provider/
│   ├── ledger/
│   ├── refund/
│   ├── idempotency/
│   ├── outbox/
│   ├── webhook/
│   ├── reconciliation/
│   ├── transport/
│   ├── database/
│   └── observability/
├── migrations/
├── api/
│   └── openapi.yaml
├── web/
├── deployments/
├── tests/
│   ├── integration/
│   └── e2e/
├── scripts/
├── docs/
│   ├── BUILD_PLAN.md
│   ├── ARCHITECTURE.md
│   ├── ADR/
│   └── TESTING.md
├── docker-compose.yml
├── Makefile
└── README.md
```

Adjust the structure when the code gives you a reason. Avoid creating
empty packages just to match this tree.

## 3.3 Core engineering rules

1.  Store money as integer minor units (`BIGINT`), never floating point.
2.  Store an explicit ISO currency code with every amount.
3.  Never add amounts across different currencies without an explicit FX
    model; FX is out of scope.
4.  Use UTC timestamps.
5.  Use UUIDs or another consistently chosen opaque identifier.
6.  Validate every payment state transition in domain logic.
7.  Never mutate posted ledger entries; correct them with compensating
    entries.
8.  Every ledger transaction must balance per currency: total debits
    equal total credits.
9.  Use database transactions for payment state changes and
    corresponding ledger postings.
10. Use a transactional outbox to bridge database commits and event
    publication.
11. Assume message delivery is at least once; consumers must be
    idempotent.
12. Do not claim exactly-once message delivery. Aim for exactly-once
    business effects through idempotency and durable constraints.
13. Scope every merchant-facing query by authenticated merchant
    identity.
14. Never trust a merchant ID supplied by the request body as
    authorization.
15. Redact secrets and sensitive values from logs.
16. Use bounded worker concurrency, timeouts, cancellation, and graceful
    shutdown.
17. Make retries bounded and observable; route exhausted work to a
    dead-letter state/queue.
18. Add indexes based on actual query patterns and measured plans.

## 3.4 Initial payment state machine

``` text
CREATED -> PROCESSING -> SUCCEEDED
                     -> FAILED

CREATED -> CANCELLED

SUCCEEDED -> PARTIALLY_REFUNDED -> REFUNDED
SUCCEEDED -> REFUNDED
```

Do not permit arbitrary transitions. A refund is a separate financial
operation and must not erase the original successful payment.

## 3.5 Event names

Start with a small versioned event set:

-   `payment.created.v1`
-   `payment.processing_started.v1`
-   `payment.succeeded.v1`
-   `payment.failed.v1`
-   `refund.created.v1`
-   `refund.succeeded.v1`
-   `webhook.delivery_requested.v1`

Each event should include an event ID, event type, schema version,
aggregate ID, merchant ID where appropriate, occurrence timestamp, and
payload. Avoid putting secrets or unnecessary personal data into events.

------------------------------------------------------------------------

# 4. Data model plan

Create migrations incrementally. Do not create every table before the
first working flow.

## 4.1 Core tables

### `merchants`

-   `id UUID PRIMARY KEY`
-   `name TEXT NOT NULL`
-   `email TEXT NOT NULL`
-   `status TEXT NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`
-   `updated_at TIMESTAMPTZ NOT NULL`

### `users`

-   `id UUID PRIMARY KEY`
-   `email TEXT UNIQUE NOT NULL`
-   `password_hash TEXT NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`

### `merchant_members`

-   `merchant_id UUID NOT NULL`
-   `user_id UUID NOT NULL`
-   `role TEXT NOT NULL`
-   Composite primary key `(merchant_id, user_id)`

### `api_keys`

-   `id UUID PRIMARY KEY`
-   `merchant_id UUID NOT NULL`
-   `key_hash TEXT NOT NULL UNIQUE`
-   `key_prefix TEXT NOT NULL`
-   `last_used_at TIMESTAMPTZ`
-   `revoked_at TIMESTAMPTZ`
-   `created_at TIMESTAMPTZ NOT NULL`

Only show the raw API secret once. Persist a secure hash, not the raw
secret.

### `payments`

-   `id UUID PRIMARY KEY`
-   `merchant_id UUID NOT NULL`
-   `amount BIGINT NOT NULL CHECK (amount > 0)`
-   `currency CHAR(3) NOT NULL`
-   `status TEXT NOT NULL`
-   `description TEXT`
-   `provider_reference TEXT`
-   `created_at TIMESTAMPTZ NOT NULL`
-   `updated_at TIMESTAMPTZ NOT NULL`

### `payment_attempts`

-   `id UUID PRIMARY KEY`
-   `payment_id UUID NOT NULL`
-   `attempt_number INT NOT NULL`
-   `provider_status TEXT NOT NULL`
-   `provider_reference TEXT`
-   `failure_code TEXT`
-   `started_at TIMESTAMPTZ NOT NULL`
-   `finished_at TIMESTAMPTZ`
-   Unique `(payment_id, attempt_number)`

### `idempotency_keys`

-   `id UUID PRIMARY KEY`
-   `merchant_id UUID NOT NULL`
-   `idempotency_key TEXT NOT NULL`
-   `request_hash TEXT NOT NULL`
-   `resource_id UUID`
-   `response_status INT`
-   `response_body JSONB`
-   `created_at TIMESTAMPTZ NOT NULL`
-   Unique `(merchant_id, idempotency_key)`

Define and document behavior for concurrent first requests and
same-key/different-payload conflicts.

### `ledger_accounts`

-   `id UUID PRIMARY KEY`
-   `merchant_id UUID`
-   `account_code TEXT NOT NULL`
-   `currency CHAR(3) NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`

Define the account model and ownership carefully. Platform-level
accounts may have a null merchant owner if the chosen schema permits it.

### `ledger_transactions`

-   `id UUID PRIMARY KEY`
-   `reference TEXT UNIQUE NOT NULL`
-   `source_type TEXT NOT NULL`
-   `source_id UUID NOT NULL`
-   `description TEXT`
-   `created_at TIMESTAMPTZ NOT NULL`

### `ledger_entries`

-   `id UUID PRIMARY KEY`
-   `ledger_transaction_id UUID NOT NULL`
-   `account_id UUID NOT NULL`
-   `direction TEXT NOT NULL CHECK (direction IN ('DEBIT','CREDIT'))`
-   `amount BIGINT NOT NULL CHECK (amount > 0)`
-   `currency CHAR(3) NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`

Enforce balanced posting in a controlled ledger posting operation within
a database transaction. Consider how to prevent unbalanced or partially
posted transactions even if application code fails.

### `outbox_events`

-   `id UUID PRIMARY KEY`
-   `aggregate_type TEXT NOT NULL`
-   `aggregate_id UUID NOT NULL`
-   `event_type TEXT NOT NULL`
-   `schema_version INT NOT NULL`
-   `payload JSONB NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`
-   `published_at TIMESTAMPTZ`
-   `publish_attempts INT NOT NULL DEFAULT 0`
-   `last_error TEXT`

### `webhook_endpoints`

-   `id UUID PRIMARY KEY`
-   `merchant_id UUID NOT NULL`
-   `url TEXT NOT NULL`
-   `secret_encrypted TEXT NOT NULL`
-   `enabled BOOLEAN NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`

For a portfolio demo, use a documented encryption-at-rest approach for
webhook secrets or a local development secret-management mechanism.
Never print secrets in logs.

### `webhook_deliveries`

-   `id UUID PRIMARY KEY`
-   `endpoint_id UUID NOT NULL`
-   `event_id UUID NOT NULL`
-   `status TEXT NOT NULL`
-   `attempt_count INT NOT NULL DEFAULT 0`
-   `next_attempt_at TIMESTAMPTZ`
-   `last_http_status INT`
-   `last_error TEXT`
-   `created_at TIMESTAMPTZ NOT NULL`
-   `delivered_at TIMESTAMPTZ`
-   Unique `(endpoint_id, event_id)`

### `refunds`

-   `id UUID PRIMARY KEY`
-   `payment_id UUID NOT NULL`
-   `merchant_id UUID NOT NULL`
-   `amount BIGINT NOT NULL CHECK (amount > 0)`
-   `currency CHAR(3) NOT NULL`
-   `status TEXT NOT NULL`
-   `created_at TIMESTAMPTZ NOT NULL`
-   `updated_at TIMESTAMPTZ NOT NULL`

## 4.2 Later tables

Add only when implementing the related milestone:

-   `settlement_batches`
-   `settlement_records`
-   `reconciliation_results`
-   `audit_logs`
-   `worker_leases` (if lease state is persisted separately)

## 4.3 Indexes to consider

Start with indexes supporting known screens and worker queries:

-   `payments (merchant_id, created_at DESC)`
-   `payments (merchant_id, status, created_at DESC)`
-   `payment_attempts (payment_id, attempt_number)`
-   `outbox_events (published_at, created_at)` with a partial index for
    unpublished rows
-   `webhook_deliveries (status, next_attempt_at)`
-   `ledger_entries (account_id, created_at)`
-   `refunds (payment_id, created_at)`

Validate indexes using `EXPLAIN (ANALYZE, BUFFERS)` after representative
data exists.

------------------------------------------------------------------------

# 5. API contract plan

Use `/v1` versioning and maintain `api/openapi.yaml`.

## Merchant endpoints

  Method   Endpoint                      Purpose
  -------- ----------------------------- ------------------------
  POST     `/v1/payments`                Create a payment
  GET      `/v1/payments`                List merchant payments
  GET      `/v1/payments/{id}`           Get payment details
  POST     `/v1/payments/{id}/cancel`    Cancel when allowed
  POST     `/v1/payments/{id}/refunds`   Create a refund
  GET      `/v1/refunds/{id}`            Get refund details
  GET      `/v1/ledger/transactions`     List ledger history
  GET      `/v1/webhook-endpoints`       List webhook endpoints
  POST     `/v1/webhook-endpoints`       Register endpoint
  GET      `/v1/webhook-deliveries`      Inspect deliveries

Require an `Idempotency-Key` for payment creation and refund creation.

## Dashboard/admin endpoints

Use a separate authorization boundary, even if these routes initially
live in the same Go process.

-   `GET /admin/metrics`
-   `GET /admin/workers`
-   `GET /admin/outbox`
-   `GET /admin/webhook-deliveries`
-   `POST /admin/webhook-deliveries/{id}/retry`
-   `POST /admin/reconciliation-runs`
-   `GET /admin/reconciliation-runs/{id}`
-   `POST /admin/simulations` (development/demo environment only)

## API behavior to document

-   Validation errors and stable error codes.
-   Authentication and authorization failures.
-   Idempotency conflict behavior.
-   Pagination and filtering.
-   Retryable versus non-retryable failures.
-   Payment status semantics.
-   Currency and amount representation.
-   Rate limits.
-   Correlation/request IDs.

------------------------------------------------------------------------

# 6. Week-by-week and day-by-day plan

The plan below assumes 5--6 focused working days per week. Day 7 is
intentionally left for rest, catch-up, or optional reading. If your pace
differs, move tasks without treating the calendar as a failure.

## Week 1 --- Product foundation and first vertical slice

**Goal:** A developer can start the system locally, authenticate as a
merchant, create a payment, persist it, and see it in the UI.

### Day 1 --- Repository and project setup

-   [ ] Create Git repository and default branch.
-   [ ] Add this file at `docs/BUILD_PLAN.md`.
-   [ ] Add `.gitignore`, `.editorconfig`, and basic README.
-   [ ] Initialize Go module.
-   [ ] Initialize React + TypeScript + Vite under `web/`.
-   [ ] Add formatting and lint commands.
-   [ ] Add a simple Makefile with `make help`.

**Cursor review:** Ask for a repository structure review. Ask it to
identify unnecessary complexity and missing developer tooling before
adding more code.

**Acceptance:** Go and frontend run locally; clean clone setup is
documented.

### Day 2 --- Local infrastructure

-   [ ] Add Docker Compose for PostgreSQL.
-   [ ] Add Redpanda and Redis containers.
-   [ ] Add health checks and persistent development volumes.
-   [ ] Add environment variable examples in `.env.example`.
-   [ ] Ensure secrets are not committed.
-   [ ] Document start/stop/reset commands.

**Cursor review:** Ask it to review container health checks,
configuration, secret handling, and whether each dependency is needed
immediately.

**Acceptance:** One documented command starts the local dependencies and
health checks pass.

### Day 3 --- Go application skeleton

-   [ ] Create API entry point.
-   [ ] Add configuration loading and validation.
-   [ ] Add structured logging.
-   [ ] Add HTTP server with timeouts.
-   [ ] Add health and readiness endpoints.
-   [ ] Add graceful shutdown.
-   [ ] Add a minimal `/healthz` test.

**Cursor review:** Ask it to review lifecycle management, context
cancellation, server timeouts, and error handling.

**Acceptance:** API starts, reports health, and shuts down cleanly.

### Day 4 --- Database and migrations

-   [ ] Choose a migration tool.
-   [ ] Add migration runner.
-   [ ] Create initial `merchants` and `users` tables.
-   [ ] Add database connection pooling.
-   [ ] Add repository interfaces only where useful.
-   [ ] Add migration integration test.

**Cursor review:** Ask it to inspect migration safety, constraints,
naming, and transaction boundaries.

**Acceptance:** Fresh database migration and test reset both work
reliably.

### Day 5 --- Authentication and merchant context

-   [ ] Implement login/session or a clearly scoped development
    authentication mechanism.
-   [ ] Implement merchant membership lookup.
-   [ ] Add merchant context to authenticated requests.
-   [ ] Implement API key creation and hashed storage.
-   [ ] Add API key authentication middleware.
-   [ ] Add revoked-key behavior.

**Cursor review:** Ask for a threat-model review of API key handling,
tenant context, and authorization.

**Acceptance:** Valid credentials authenticate; invalid/revoked
credentials fail; raw API keys are not persisted or logged.

### Day 6 --- First end-to-end merchant screen

-   [ ] Build app shell and navigation.
-   [ ] Add sign-in/development entry flow.
-   [ ] Add merchant overview placeholder.
-   [ ] Add payment list page with empty state.
-   [ ] Connect frontend to Go API.
-   [ ] Add frontend loading and error states.

**Cursor review:** Ask it to review API client structure, error
handling, component boundaries, and accessibility basics.

**Acceptance:** A user can enter the app and view an empty merchant
payment list.

### Week 1 milestone

-   [ ] Local environment starts from documented instructions.
-   [ ] API and frontend run.
-   [ ] Database migrations work.
-   [ ] Merchant authentication context exists.
-   [ ] Initial UI connects to the API.
-   [ ] CI runs basic Go and frontend checks.

**Do not proceed** if local setup is unreliable or merchant identity is
not securely established.

------------------------------------------------------------------------

## Week 2 --- Payment domain and simulated provider

**Goal:** Payment creation and asynchronous processing work end to end,
with correct idempotency behavior.

### Day 1 --- Domain design

-   [ ] Define payment entity and status enum.
-   [ ] Define valid state transitions.
-   [ ] Define amount/currency value representation.
-   [ ] Define payment creation request/response.
-   [ ] Define domain errors.
-   [ ] Write state-machine unit tests before handler code.

**Cursor review:** Ask it to challenge invalid transitions, terminal
states, and money representation.

**Acceptance:** State transitions are documented and tested without a
database.

### Day 2 --- Payment persistence

-   [ ] Add `payments` and `payment_attempts` migrations.
-   [ ] Implement payment repository.
-   [ ] Add merchant-scoped query methods.
-   [ ] Add create/get/list API handlers.
-   [ ] Add pagination and filters.
-   [ ] Add repository integration tests.

**Cursor review:** Ask it to review SQL correctness, tenant scoping,
transaction use, and query patterns.

**Acceptance:** Payments persist and cannot be read across merchants.

### Day 3 --- Idempotency

-   [ ] Add `idempotency_keys` migration.
-   [ ] Define request canonicalization and request hash.
-   [ ] Implement same-key/same-payload behavior.
-   [ ] Implement same-key/different-payload conflict.
-   [ ] Handle simultaneous requests safely with database constraints
    and transactions.
-   [ ] Add concurrency tests.

**Cursor review:** Ask it to find race conditions and explain how the
database constraint protects concurrent requests.

**Acceptance:** Concurrent duplicate requests resolve to one payment
resource; conflicting payload reuse is rejected.

### Day 4 --- Provider simulator

-   [ ] Define a provider interface.
-   [ ] Implement deterministic simulator outcomes.
-   [ ] Support success, decline, timeout, and temporary error.
-   [ ] Generate synthetic provider references.
-   [ ] Record provider attempts.
-   [ ] Add tests for each outcome.

**Cursor review:** Ask it to review interface design, timeout handling,
and whether provider errors are classified correctly.

**Acceptance:** Payment processing can be tested without any real
payment provider.

### Day 5 --- Asynchronous payment worker

-   [ ] Define payment-processing job/event payload.
-   [ ] Add a basic worker process.
-   [ ] Implement bounded concurrency.
-   [ ] Add context-aware provider calls.
-   [ ] Update payment state through domain logic.
-   [ ] Add worker tests.

**Cursor review:** Ask it to review worker lifecycle, goroutine safety,
cancellation, and shutdown behavior.

**Acceptance:** A created payment can be processed asynchronously and
reach a valid status.

### Day 6 --- Frontend payment flow

-   [ ] Add create-payment form for demo use.
-   [ ] Add transaction table.
-   [ ] Add payment detail view.
-   [ ] Show status and provider attempts.
-   [ ] Add refresh/polling for status changes.
-   [ ] Add empty, loading, and error states.

**Cursor review:** Ask it to review UI state handling, API error
mapping, and whether the user can understand processing versus failure.

**Acceptance:** Create a synthetic payment and watch its status update
in the dashboard.

### Week 2 milestone

-   [ ] Payment state machine tested.
-   [ ] Idempotency works under concurrency.
-   [ ] Provider simulator has deterministic outcomes.
-   [ ] Payment worker processes jobs.
-   [ ] Dashboard displays payment details.
-   [ ] Merchant isolation tests pass.

------------------------------------------------------------------------

## Week 3 --- Double-entry ledger and refunds

**Goal:** Every financially completed operation produces balanced,
auditable ledger entries.

### Day 1 --- Accounting model

-   [ ] Define platform and merchant account types.
-   [ ] Define debit/credit semantics for a successful simulated
    payment.
-   [ ] Define how fees are represented, if included.
-   [ ] Define refund posting semantics.
-   [ ] Write example journal entries in documentation.
-   [ ] Review the accounting model before implementing it.

**Cursor review:** Ask it to challenge the accounting examples. Do not
rely on the model to invent accounting policy; explicitly document the
simplified assumptions of this simulator.

**Acceptance:** Each sample transaction has debits equal to credits per
currency.

### Day 2 --- Ledger schema and posting

-   [ ] Add ledger accounts, transactions, and entries migrations.
-   [ ] Implement a ledger posting use case.
-   [ ] Enforce positive amounts and valid directions.
-   [ ] Enforce balanced postings in a controlled transaction.
-   [ ] Add unique business references to prevent duplicate postings.
-   [ ] Add integration tests.

**Cursor review:** Ask it to inspect how the implementation prevents
partial or unbalanced postings, including concurrent calls.

**Acceptance:** Invalid or unbalanced postings cannot commit.

### Day 3 --- Connect ledger to payment success

-   [ ] Define when ledger posting occurs.
-   [ ] Update payment success use case and ledger posting atomically.
-   [ ] Ensure retries cannot post twice.
-   [ ] Add rollback/failure tests.
-   [ ] Add ledger history API.
-   [ ] Add consistency test queries.

**Cursor review:** Ask it to inspect transaction boundaries and
duplicate-event behavior.

**Acceptance:** Successful payment and ledger posting are consistent;
duplicate processing does not duplicate entries.

### Day 4 --- Refund domain

-   [ ] Define refund state machine.
-   [ ] Add refunds migration.
-   [ ] Implement refund creation.
-   [ ] Enforce cumulative refund amount not exceeding
    captured/successful amount.
-   [ ] Handle concurrent refund requests safely.
-   [ ] Add refund unit and integration tests.

**Cursor review:** Ask it to identify over-refund races and verify the
database locking/transaction strategy.

**Acceptance:** Concurrent refund attempts cannot exceed the refundable
amount.

### Day 5 --- Refund provider simulation and ledger

-   [ ] Add simulated refund outcome.
-   [ ] Process refund asynchronously if the architecture requires it.
-   [ ] Post balanced refund entries.
-   [ ] Add retry-safe refund processing.
-   [ ] Add refund history API.
-   [ ] Test provider timeout and duplicate callback scenarios.

**Cursor review:** Ask it to check that a failed refund does not create
a successful financial posting.

**Acceptance:** Successful refunds create balanced compensating entries;
failed refunds do not falsely change financial balances.

### Day 6 --- Ledger UI

-   [ ] Build ledger transaction list.
-   [ ] Show debit and credit lines.
-   [ ] Add account and currency filters.
-   [ ] Link ledger records to payments/refunds.
-   [ ] Add refund action and confirmation.
-   [ ] Add audit timeline to payment detail.

**Cursor review:** Ask it to review amount formatting, traceability, and
whether the UI distinguishes payment status from ledger status.

**Acceptance:** A reviewer can trace a payment/refund from the dashboard
to its journal entries.

### Week 3 milestone

-   [ ] Balanced ledger invariant is enforced.
-   [ ] Payment and ledger updates are transactionally consistent.
-   [ ] Duplicate processing cannot duplicate postings.
-   [ ] Refund overrun is prevented under concurrency.
-   [ ] UI exposes the audit trail.

------------------------------------------------------------------------

## Week 4 --- Outbox, Redpanda, and distributed workers

**Goal:** Database commits and event publication are reliably connected,
and consumers safely handle duplicate delivery.

### Day 1 --- Event contract

-   [ ] Define versioned event envelope.
-   [ ] Define event IDs and aggregate IDs.
-   [ ] Define event payloads for payment lifecycle.
-   [ ] Define topic names and partition keys.
-   [ ] Document compatibility rules.
-   [ ] Add event serialization tests.

**Cursor review:** Ask it to review schema evolution, event size,
privacy, and partition ordering assumptions.

**Acceptance:** Event contracts are documented and validated by tests.

### Day 2 --- Transactional outbox

-   [ ] Add outbox migration.
-   [ ] Write payment and outbox event in one DB transaction.
-   [ ] Add unpublished-event query with safe row claiming.
-   [ ] Add publisher process.
-   [ ] Track attempts and errors.
-   [ ] Test publisher crash points.

**Cursor review:** Ask it to analyze the crash window before and after
broker publish and explain why duplicates remain possible.

**Acceptance:** Committed outbox events are retried until published; no
event is lost in the tested DB/broker failure scenarios.

### Day 3 --- Redpanda integration

-   [ ] Add producer configuration.
-   [ ] Add consumer configuration.
-   [ ] Create topics via documented local setup or initialization
    script.
-   [ ] Add publish/consume integration tests.
-   [ ] Add message correlation IDs.
-   [ ] Document broker outage behavior.

**Cursor review:** Ask it to review acknowledgements, delivery
semantics, consumer offsets, and shutdown.

**Acceptance:** Local event round-trip works and broker errors are
observable.

### Day 4 --- Idempotent consumers

-   [ ] Add consumer processed-event/deduplication strategy.
-   [ ] Make payment worker safe for duplicate events.
-   [ ] Make ledger posting safe for repeated handling.
-   [ ] Define retryable versus terminal errors.
-   [ ] Add poison-message handling.
-   [ ] Add duplicate-delivery tests.

**Cursor review:** Ask it to find every side effect that could happen
twice.

**Acceptance:** Replaying the same event does not duplicate financial
effects.

### Day 5 --- Worker recovery and operations

-   [ ] Implement bounded retry and backoff with jitter.
-   [ ] Implement lease/claim or equivalent recovery strategy where
    needed.
-   [ ] Add maximum attempts and dead-letter handling.
-   [ ] Add graceful shutdown.
-   [ ] Add worker health/heartbeat.
-   [ ] Test process termination during work.

**Cursor review:** Ask it to review lease expiry, duplicate workers,
stuck jobs, and shutdown races.

**Acceptance:** A killed worker does not permanently strand recoverable
work.

### Day 6 --- Operations UI

-   [ ] Show worker status.
-   [ ] Show queue/backlog information available from the system.
-   [ ] Show outbox pending/failed counts.
-   [ ] Show dead-letter items.
-   [ ] Add controlled replay action for authorized operators.
-   [ ] Add warning/confirmation UI for replay.

**Cursor review:** Ask it to review whether operational actions are
safe, auditable, and permission-protected.

**Acceptance:** Operators can see and investigate processing health
without direct database access.

### Week 4 milestone

-   [ ] Outbox pattern implemented.
-   [ ] Redpanda event flow works.
-   [ ] Consumers tolerate duplicate delivery.
-   [ ] Worker crash recovery demonstrated.
-   [ ] Dead-letter and replay workflow documented.

------------------------------------------------------------------------

## Week 5 --- Webhooks and reconciliation

**Goal:** Merchants receive reliable event notifications and finance
operators can detect settlement discrepancies.

### Day 1 --- Webhook endpoint management

-   [ ] Add endpoint create/list/disable APIs.
-   [ ] Validate allowed URL schemes and destinations.
-   [ ] Store secrets safely.
-   [ ] Add event subscription selection.
-   [ ] Add merchant-scoped authorization.
-   [ ] Add frontend endpoint configuration.

**Cursor review:** Ask it to review webhook SSRF risks, secret storage,
tenant isolation, and URL validation. For local development, document
safe test destinations.

**Acceptance:** A merchant can configure and disable a webhook endpoint
safely.

### Day 2 --- Webhook signing and delivery

-   [ ] Define canonical signing payload.
-   [ ] Implement HMAC-SHA256 signatures.
-   [ ] Add timestamp and event ID to delivery headers.
-   [ ] Implement HTTP timeout and response handling.
-   [ ] Persist delivery attempts.
-   [ ] Add signature verification example for merchants.

**Cursor review:** Ask it to review signature verification, replay
considerations, and secret leakage risks.

**Acceptance:** A test receiver can verify the signature and reject
invalid signatures.

### Day 3 --- Retry and replay

-   [ ] Implement exponential backoff with jitter.
-   [ ] Define retryable response codes and network errors.
-   [ ] Add max attempts and terminal status.
-   [ ] Add manual replay.
-   [ ] Ensure each delivery attempt is recorded.
-   [ ] Add tests for repeated failure and eventual success.

**Cursor review:** Ask it to inspect retry storms, concurrency, and
whether replay can duplicate downstream merchant actions.

**Acceptance:** A temporarily unavailable receiver can later receive the
event, with an auditable attempt history.

### Day 4 --- Reconciliation model

-   [ ] Define synthetic settlement file format.
-   [ ] Define matching keys and matching rules.
-   [ ] Define mismatch categories.
-   [ ] Add settlement batch and record migrations.
-   [ ] Generate sample files with known discrepancies.
-   [ ] Document reconciliation assumptions.

**Cursor review:** Ask it to challenge matching logic, duplicate
records, missing records, and currency/amount comparisons.

**Acceptance:** Test fixtures cover matched, missing, duplicate, and
amount-mismatch cases.

### Day 5 --- Reconciliation engine

-   [ ] Parse and validate CSV.
-   [ ] Match provider references to internal payments.
-   [ ] Detect missing/duplicate/mismatched records.
-   [ ] Persist reconciliation results.
-   [ ] Make repeated file processing safe.
-   [ ] Add integration tests.

**Cursor review:** Ask it to review large-file handling, transaction
boundaries, deterministic matching, and idempotent batch processing.

**Acceptance:** Every deliberately seeded discrepancy is detected and
classified.

### Day 6 --- Reconciliation UI

-   [ ] Add settlement upload screen.
-   [ ] Show batch processing status.
-   [ ] Show summary counts and amount totals.
-   [ ] Show mismatch table and details.
-   [ ] Add filters and export if time allows.
-   [ ] Link records to internal payment details.

**Cursor review:** Ask it to review operator workflow, error
presentation, and auditability.

**Acceptance:** Finance operator can upload a synthetic file and
investigate discrepancies.

### Week 5 milestone

-   [ ] Signed webhook delivery works.
-   [ ] Retry and replay are observable.
-   [ ] Settlement CSV can be processed.
-   [ ] Reconciliation detects seeded discrepancies.
-   [ ] Dashboard supports investigation.

------------------------------------------------------------------------

## Week 6 --- Observability, load tests, and performance

**Goal:** Understand system behavior using measurements, not guesses.

### Day 1 --- Structured logs and correlation

-   [ ] Standardize structured log fields.
-   [ ] Add request ID and correlation ID.
-   [ ] Propagate correlation IDs through events and workers.
-   [ ] Redact secrets and sensitive payloads.
-   [ ] Add useful error context.
-   [ ] Test log fields for critical flows.

**Cursor review:** Ask it to inspect whether logs are actionable without
exposing credentials or sensitive information.

**Acceptance:** A payment can be traced across API, outbox, worker, and
webhook logs.

### Day 2 --- Metrics

-   [ ] Add Prometheus metrics endpoint.
-   [ ] Add request count and latency histograms.
-   [ ] Add payment outcome counters.
-   [ ] Add queue and worker metrics.
-   [ ] Add webhook retry metrics.
-   [ ] Add database pool metrics where available.

**Cursor review:** Ask it to check metric labels for high-cardinality
problems and sensitive identifiers.

**Acceptance:** Metrics expose service health and processing behavior
without creating unbounded labels.

### Day 3 --- Distributed tracing

-   [ ] Instrument HTTP requests.
-   [ ] Instrument database operations where practical.
-   [ ] Instrument producer and consumer boundaries.
-   [ ] Propagate trace context through message headers.
-   [ ] Add trace backend to local demo if practical.
-   [ ] Document one end-to-end trace.

**Cursor review:** Ask it to review context propagation and span
boundaries.

**Acceptance:** A trace can show the main path from payment request to
asynchronous processing.

### Day 4 --- Grafana dashboards and alerts

-   [ ] Add dashboard for API latency and errors.
-   [ ] Add payment success/failure metrics.
-   [ ] Add queue backlog and worker health.
-   [ ] Add webhook delivery outcomes.
-   [ ] Add a few meaningful alert rules.
-   [ ] Document alert thresholds as demo assumptions.

**Cursor review:** Ask it to review whether each chart supports an
operational question.

**Acceptance:** A reviewer can identify a simulated processing problem
from dashboards.

### Day 5 --- Load-test design and baseline

-   [ ] Create k6 scenarios for payment creation and reads.
-   [ ] Define ramp-up, steady-state, and ramp-down.
-   [ ] Seed synthetic merchants and payments.
-   [ ] Record machine and environment details.
-   [ ] Run baseline test.
-   [ ] Save raw results and summary.

**Cursor review:** Ask it to review whether the test measures the
intended path and avoids misleading conclusions.

**Acceptance:** Reproducible baseline report exists.

### Day 6 --- Optimize based on evidence

-   [ ] Inspect slow queries and `EXPLAIN ANALYZE`.
-   [ ] Review connection pool behavior.
-   [ ] Review worker concurrency and queue backlog.
-   [ ] Fix one or two measured bottlenecks.
-   [ ] Rerun the same load test.
-   [ ] Document before/after results.

**Cursor review:** Ask it to challenge whether the optimization is
supported by measurements and whether it creates correctness risks.

**Acceptance:** Before/after results are comparable and limitations are
documented.

### Week 6 milestone

-   [ ] Correlation IDs span asynchronous flows.
-   [ ] Useful metrics and traces exist.
-   [ ] Grafana shows core health indicators.
-   [ ] Load test is reproducible.
-   [ ] At least one evidence-based optimization is documented, if a
    bottleneck was found.

------------------------------------------------------------------------

## Week 7 --- Security, resilience, and end-to-end quality

**Goal:** Validate that the system behaves safely under hostile input
and realistic failure.

### Day 1 --- Threat model and authorization

-   [ ] List assets, trust boundaries, and threat actors.
-   [ ] Review merchant isolation on every endpoint.
-   [ ] Review admin authorization.
-   [ ] Review API key lifecycle.
-   [ ] Review CORS, CSRF/session choices, and rate limiting as
    applicable.
-   [ ] Record unresolved risks.

**Cursor review:** Ask for a threat-model review, not just a code-style
review.

**Acceptance:** Threat model and security checklist are documented;
critical access-control tests pass.

### Day 2 --- Input, secrets, and webhook security

-   [ ] Validate request size and fields.
-   [ ] Review SQL query construction.
-   [ ] Review URL validation and SSRF protections.
-   [ ] Review webhook secret encryption/storage.
-   [ ] Review log redaction.
-   [ ] Add dependency/security scanning to CI.

**Cursor review:** Ask it to identify attack paths and explain realistic
mitigations.

**Acceptance:** No known critical secret leakage or cross-tenant access
issue remains in the tested scope.

### Day 3 --- Concurrency and race testing

-   [ ] Run Go race detector.
-   [ ] Stress idempotency with concurrent requests.
-   [ ] Stress simultaneous refunds.
-   [ ] Stress duplicate event consumption.
-   [ ] Stress webhook replay.
-   [ ] Fix race conditions and add regression tests.

**Cursor review:** Ask it to inspect shared state and transaction
isolation assumptions.

**Acceptance:** Relevant tests pass with `go test -race`; concurrency
invariants hold.

### Day 4 --- Failure injection

-   [ ] Stop Redpanda during outbox publication.
-   [ ] Kill payment worker during processing.
-   [ ] Simulate provider timeout.
-   [ ] Make webhook receiver unavailable.
-   [ ] Restart dependencies and observe recovery.
-   [ ] Capture logs, metrics, and expected outcomes.

**Cursor review:** Ask it to compare observed behavior against the
intended recovery design.

**Acceptance:** Each failure scenario has reproducible steps, observed
result, and evidence.

### Day 5 --- End-to-end tests

-   [ ] Merchant creates payment.
-   [ ] Payment reaches success/failure.
-   [ ] Ledger is balanced.
-   [ ] Merchant receives webhook.
-   [ ] Merchant creates refund.
-   [ ] Reconciliation detects a discrepancy.
-   [ ] Unauthorized cross-merchant access is rejected.

**Cursor review:** Ask it to review test reliability and whether
assertions verify business outcomes rather than implementation details.

**Acceptance:** Core merchant and operator journeys pass in a clean
environment.

### Day 6 --- Bug fixing and release candidate

-   [ ] Fix highest-risk bugs.
-   [ ] Remove debug routes and unsafe demo controls from non-demo
    environments.
-   [ ] Check migrations from empty database.
-   [ ] Check restart behavior.
-   [ ] Check frontend error and empty states.
-   [ ] Tag a release candidate.

**Cursor review:** Ask for a release-blocker review. Request severity
and evidence for each finding.

**Acceptance:** No known critical bug blocks the demo.

### Week 7 milestone

-   [ ] Security and tenant-isolation tests pass.
-   [ ] Race detector passes for relevant packages.
-   [ ] Failure scenarios are documented.
-   [ ] Core E2E flows pass.
-   [ ] Release candidate is usable from a clean setup.

------------------------------------------------------------------------

## Week 8 --- Deployment, documentation, and portfolio presentation

**Goal:** Turn the engineering work into a project another engineer can
understand, run, inspect, and discuss.

### Day 1 --- Deployment readiness

-   [ ] Separate local and demo configuration.
-   [ ] Use environment variables/secrets for deployment.
-   [ ] Add health and readiness checks.
-   [ ] Configure database migrations.
-   [ ] Configure process shutdown and restart behavior.
-   [ ] Document resource requirements.

**Cursor review:** Ask it to review deployment assumptions and failure
modes.

**Acceptance:** Deployment configuration is reproducible and secrets are
not in source control.

### Day 2 --- CI/CD and release

-   [ ] Run formatting, lint, unit, and integration checks in CI.
-   [ ] Build API and worker images.
-   [ ] Build frontend.
-   [ ] Add migration validation.
-   [ ] Add release tagging.
-   [ ] Deploy demo if budget and hosting allow.

**Cursor review:** Ask it to review pipeline safety, caching, artifact
reproducibility, and migration risks.

**Acceptance:** A clean commit can pass CI and produce deployable
artifacts.

### Day 3 --- Architecture and design documentation

-   [ ] Draw system context diagram.
-   [ ] Draw payment sequence diagram.
-   [ ] Draw outbox/consumer failure sequence.
-   [ ] Draw ledger posting example.
-   [ ] Add ER diagram.
-   [ ] Write architecture decision records.

**Cursor review:** Ask it to check that diagrams match the actual
implementation, not an aspirational design.

**Acceptance:** A new engineer can understand the system without reading
every file.

### Day 4 --- Test and performance report

-   [ ] Document test commands.
-   [ ] Record unit/integration/E2E results.
-   [ ] Publish load-test environment and methodology.
-   [ ] Record throughput and latency results.
-   [ ] Document failure-injection outcomes.
-   [ ] List limitations and known issues.

**Cursor review:** Ask it to challenge unsupported claims and make the
report reproducible.

**Acceptance:** Every performance or reliability claim has evidence.

### Day 5 --- Demo experience

-   [ ] Create synthetic demo merchant and transactions.
-   [ ] Prepare a successful payment walkthrough.
-   [ ] Prepare duplicate-request demonstration.
-   [ ] Prepare worker crash/recovery demonstration.
-   [ ] Prepare webhook failure/retry demonstration.
-   [ ] Prepare reconciliation discrepancy demonstration.

**Cursor review:** Ask it to review the demo narrative and identify
confusing or risky steps.

**Acceptance:** A five-to-eight-minute demo shows product value and
technical depth.

### Day 6 --- Resume and final review

-   [ ] Write project summary.
-   [ ] Add screenshots and demo link.
-   [ ] Add architecture and test report links.
-   [ ] Write resume bullets using verified metrics only.
-   [ ] Review GitHub repository presentation.
-   [ ] Create final release tag.

**Cursor review:** Ask it to review the repository as a hiring manager
and as a senior Go engineer. Ask for the three most important remaining
improvements.

**Acceptance:** The project is understandable, runnable, testable, and
honestly presented.

### Week 8 milestone

-   [ ] Public or reproducible demo available.
-   [ ] CI/CD works.
-   [ ] Documentation matches code.
-   [ ] Test and performance evidence published.
-   [ ] Resume bullets contain only verified claims.
-   [ ] Final demo can be completed without manual database edits.

------------------------------------------------------------------------

# 7. Cursor senior-engineer review workflow

Use the following prompts as needed. Cursor should review the current
repository state and this plan, not assume that planned work has already
been implemented.

## 7.1 Start-of-task planning prompt

``` text
Act as my senior Go/full-stack engineering mentor for the PayFlow project.

Read docs/BUILD_PLAN.md and inspect the current repository state.

I am a mid-level engineer and I will write the implementation myself.
Do not implement the task for me.

For the next task, help me:
1. Explain the problem and why it matters.
2. Identify the relevant existing code and dependencies.
3. Propose the smallest sensible design.
4. Explain alternatives and trade-offs.
5. Identify edge cases and failure scenarios.
6. Define tests and acceptance criteria.
7. Break the work into small implementation steps.

Ask me questions if a requirement is ambiguous. Do not invent completed work.
```

## 7.2 Design review prompt

``` text
Review my proposed design as a senior engineer.

Focus on:
- correctness and domain invariants
- database transaction boundaries
- concurrency and race conditions
- distributed-system failure modes
- security and tenant isolation
- operational complexity
- testability and maintainability

Do not rewrite the design immediately.
First list the risks, explain why they matter, and rank them:
BLOCKER, HIGH, MEDIUM, LOW.

Then suggest the smallest changes that address the important risks.
Explain concepts I may not understand.
```

## 7.3 Code review prompt

``` text
Review only the code changes in my current diff as a senior engineer.

Do not edit files or automatically fix issues.

Check:
1. Correctness and edge cases.
2. Go idioms, error handling, context usage, and goroutine safety.
3. SQL safety, constraints, transactions, and query performance.
4. API behavior and backward compatibility.
5. Authentication, authorization, and tenant isolation.
6. Logging and sensitive-data exposure.
7. Tests and missing failure scenarios.
8. Maintainability and unnecessary abstractions.

For each finding provide:
- Severity: BLOCKER / HIGH / MEDIUM / LOW
- File and relevant function/line
- What is wrong
- A realistic failure scenario
- A suggested fix
- A test that would prevent regression

Do not report stylistic preferences as bugs.
If the code is sound, say so and mention remaining limitations.
```

## 7.4 Test-design prompt

``` text
Help me design tests for this feature without writing the implementation.

Identify:
- happy paths
- invalid inputs
- boundary conditions
- concurrency cases
- duplicate requests/events
- dependency failures
- recovery behavior
- authorization and tenant-isolation cases

For each test, state the setup, action, and expected result.
Prioritize tests that protect financial correctness and data integrity.
```

## 7.5 Debugging mentor prompt

``` text
Help me debug this issue like a senior engineer.

Do not jump straight to a code change.
First:
1. Restate the observed behavior.
2. Separate facts from assumptions.
3. List plausible causes in priority order.
4. Suggest the smallest diagnostic step.
5. Explain what each possible result would mean.

Wait for my findings before recommending a fix.
After the fix, help me add a regression test.
```

## 7.6 Architecture decision record prompt

``` text
Help me write an Architecture Decision Record for this decision.

Include:
- Context
- Problem
- Constraints
- Options considered
- Decision
- Why this option
- Trade-offs
- Failure modes
- Consequences
- What evidence could make us revisit the decision

Do not invent evidence or claim a benchmark was run unless I provide results.
```

## 7.7 Weekly senior review prompt

``` text
Review PayFlow against docs/BUILD_PLAN.md.

Inspect the actual repository and tests.
Compare implemented behavior with the current milestone acceptance criteria.

Return:
1. What is demonstrably complete.
2. What is partially complete.
3. What is not started.
4. Bugs or risks found.
5. Tests and evidence missing.
6. Whether the next milestone should start.
7. The three highest-priority next tasks.

Do not use the calendar week alone to decide progress.
Do not mark work complete based only on files or code existing.
```

## 7.8 Refactoring review prompt

``` text
Review whether this code needs refactoring now.

Prioritize:
- correctness
- clear domain boundaries
- understandable control flow
- testability
- duplicated business logic
- operational safety

Avoid speculative abstractions and premature microservice extraction.
Tell me what should remain simple.
If refactoring is worthwhile, propose small steps and tests that preserve behavior.
```

------------------------------------------------------------------------

# 8. Progress tracking

Update this section regularly. The day numbers are planning references,
not a strict schedule.

## 8.1 Current status

-   **Current milestone:** Not started
-   **Actual start date:** TBD
-   **Current focus:** Repository and architecture foundation
-   **Current blockers:** None recorded
-   **Last reviewed commit:** TBD
-   **Next task:** Day 1 --- Repository and project setup

## 8.2 Milestone tracker

-   [ ] M1 --- Foundation and first vertical slice
-   [ ] M2 --- Payment domain and provider simulator
-   [ ] M3 --- Ledger and refunds
-   [ ] M4 --- Outbox and distributed workers
-   [ ] M5 --- Webhooks and reconciliation
-   [ ] M6 --- Observability and performance
-   [ ] M7 --- Security and resilience
-   [ ] M8 --- Deployment and portfolio

## 8.3 Progress log

Append a new entry after each meaningful work session.

``` text
### YYYY-MM-DD — Session N

Completed:
- ...

Evidence:
- Tests:
- Demo/manual verification:
- Commit:

Decisions:
- ...

Problems/blockers:
- ...

Cursor review findings:
- BLOCKER:
- HIGH:
- MEDIUM:
- LOW:

Next:
- ...
```

## 8.4 Definition of task completion

A task is complete only when:

-   [ ] The implementation meets the stated acceptance criteria.
-   [ ] Relevant tests exist and pass.
-   [ ] Failure cases have been considered.
-   [ ] The code has been reviewed.
-   [ ] No unresolved blocker remains.
-   [ ] Documentation is updated where behavior or decisions changed.
-   [ ] The actual result is recorded in the progress log.

------------------------------------------------------------------------

# 9. Adaptive schedule rules

The 8-week plan is a map, not a contract.

## If progress is faster

-   Complete the current milestone's acceptance criteria first.
-   Ask Cursor for a review of the next milestone's dependencies.
-   Pull forward a later task only if its prerequisites are satisfied.
-   Do not skip tests, security, or documentation because implementation
    was fast.
-   Record the actual completion date.

## If progress is slower

-   Identify whether the delay is caused by learning, unclear design,
    implementation complexity, or a bug.
-   Reduce P1/P2 scope before reducing correctness work.
-   Split a large task into smaller deliverables.
-   Ask Cursor to explain the difficult concept and suggest a smaller
    experiment.
-   Update the schedule based on evidence.

## If architecture changes

-   Explain the reason.
-   Record an ADR in `docs/ADR/`.
-   Update diagrams and this plan.
-   Identify affected tests and milestones.
-   Do not preserve a bad design merely because the original plan
    mentioned it.

## Weekly review questions

1.  What can I demonstrate now that I could not demonstrate last week?
2.  Which financial or system invariant is now enforced?
3.  What happens if a dependency fails at the worst possible point?
4.  What evidence proves the feature works?
5.  What did I learn well enough to explain in an interview?
6.  What is the highest-risk unfinished item?

------------------------------------------------------------------------

# 10. Final acceptance and portfolio evidence

Before calling PayFlow complete, gather evidence for the following.

## Product demonstration

-   [ ] Merchant can authenticate.
-   [ ] Merchant can create a payment through the API.
-   [ ] Duplicate request does not duplicate the payment.
-   [ ] Payment is processed asynchronously.
-   [ ] Payment details show provider attempts and status history.
-   [ ] Ledger entries are balanced.
-   [ ] Refunds cannot exceed the refundable amount.
-   [ ] Webhook signature can be verified.
-   [ ] Failed webhook can be retried.
-   [ ] Settlement discrepancies are detected.
-   [ ] Operator can inspect worker and queue health.

## Engineering evidence

-   [ ] Architecture diagram.
-   [ ] ER diagram.
-   [ ] OpenAPI specification.
-   [ ] ADRs for important decisions.
-   [ ] Unit and integration test results.
-   [ ] End-to-end test results.
-   [ ] Race detector results.
-   [ ] Load-test methodology and output.
-   [ ] Failure-injection report.
-   [ ] CI workflow.
-   [ ] Reproducible local setup.

## Resume metrics to collect

Do not invent metrics. Measure and record:

  -----------------------------------------------------------------------
  Metric                              Evidence
  ----------------------------------- -----------------------------------
  API throughput                      k6 requests/second

  API latency                         p50, p95, p99

  Concurrent request correctness      Idempotency stress test

  Financial correctness               Balanced ledger invariant test

  Worker recovery                     Time and outcome after worker
                                      termination

  Outbox reliability                  Recovery after broker outage

  Webhook reliability                 Attempts and eventual delivery in
                                      test scenarios

  Reconciliation accuracy             Seeded discrepancy detection
                                      results

  Test coverage                       Go coverage report, with package
                                      context

  Resource usage                      CPU and memory under a documented
                                      load
  -----------------------------------------------------------------------

## Example final resume entry

**PayFlow --- Distributed Payment Processing & Ledger Platform**\
*Go, React, TypeScript, PostgreSQL, Redpanda, Redis, Docker,
OpenTelemetry*

-   Designed and developed a payment processing platform with
    asynchronous Go workers, merchant APIs, and a React operations
    dashboard.
-   Implemented idempotent payment operations and transactional outbox
    publishing to handle duplicate requests and unreliable event
    delivery.
-   Built a double-entry ledger with transactional posting and refund
    controls to enforce financial consistency.
-   Developed webhook delivery, retry/replay workflows, and settlement
    reconciliation for operational reliability.
-   Instrumented the system and benchmarked API throughput, latency, and
    worker recovery under documented load and failure scenarios.

Replace or extend these bullets with measured results after the project
is complete.

------------------------------------------------------------------------

# 11. First action: begin with design, not code generation

Your first task is not to ask Cursor to build PayFlow.

Ask Cursor to:

1.  Read this plan.
2.  Inspect the empty/new repository.
3.  Challenge the architecture and scope.
4.  Identify the first three decisions you need to make.
5.  Explain the trade-offs in language suitable for a mid-level
    engineer.
6.  Wait for your approval before suggesting implementation steps.

**The principle:** You are the engineer. Cursor is your reviewer and
mentor. The project is successful when you understand, can defend, and
can demonstrate the code you wrote.
