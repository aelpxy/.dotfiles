# API design guidelines

Covers network APIs: HTTP + JSON, gRPC, WebSockets, and async events and webhooks. Language rules in the Go, Rust, and TypeScript guidelines still apply to the code behind them.

## Principles

- The contract comes first: write or change the spec (OpenAPI, `.proto`, event schema) before the handler.
- Design for the client's task, not the database schema; never expose tables, internal IDs, or storage details.
- Consistency over local taste: one way to name, paginate, filter, and fail across the whole API.
- Make invalid requests unrepresentable in the schema; validate everything else at the boundary and reject early.
- Additive changes only on a published version; anything else is a new version.
- Smallest surface that solves the need; every field and endpoint is a promise to keep.

## Naming

- JSON fields, query params, and event fields are `snake_case`; enum values are lowercase `snake_case` strings.
- Resource paths are plural lowercase nouns with hyphens: `/v1/build-jobs/{id}`.
- Booleans are predicates: `is_active`, `has_access`.
- Units in names when the type doesn't carry them: `timeout_ms`, `size_bytes`.
- Same concept, same name everywhere; never `user_id` in one place and `owner` in another for the same thing.

## Data types

- IDs are opaque strings with a type prefix (`usr_01J9...`); never expose auto-increment integers.
- Timestamps are RFC 3339 strings in UTC with a `_at` suffix: `created_at`, `expires_at`.
- Durations are integers with the unit in the name, or ISO 8601 durations; never bare numbers.
- Money is an integer in the minor unit plus an ISO 4217 `currency`; never floats.
- Integers that can exceed 2^53 are strings.
- Enums are open: clients must handle unknown values, so document that and never reuse a removed value.
- Omit absent fields; never send `null` in responses, events, or WebSocket messages. The only `null` is in a Merge Patch request body, where it clears a field.
- No polymorphic fields that change type; use a `type` discriminator with a fixed set of shapes.

## HTTP resources and methods

- Resource-oriented: `GET` reads, `POST` creates or runs an action, `PATCH` partial update, `PUT` full replace, `DELETE` removes.
- `GET`, `PUT`, and `DELETE` are idempotent and have no side effects beyond their meaning; `GET` never changes state.
- Actions that don't fit CRUD are `POST /v1/resources/{id}:action` or a sub-resource (`/cancel`); pick one style per API.
- Nest at most one level: `/v1/projects/{id}/members`, not deeper. Use filters for the rest.
- `PATCH` uses JSON Merge Patch (`application/merge-patch+json`); fields not sent are unchanged.
- Create returns `201` with the full resource and a `Location` header.
- Delete returns `204`, including when the resource is already deleted, so a retried delete succeeds.
- Responses return the resource itself at the top level; no `{ "data": ... }` wrapper except for lists.

## HTTP status codes

- `200` ok, `201` created, `202` accepted for async work, `204` no body.
- `400` malformed or invalid input, `401` missing or bad credentials, `403` authenticated but not allowed, `404` not found or hidden, `409` state conflict, `412` precondition failed, `422` only for a reused idempotency key, `429` rate limited. Validation errors are `400`.
- `500` unexpected server failure, `502`/`503`/`504` upstream or availability problems.
- Return `404`, not `403`, when the caller must not learn the resource exists.
- Never `200` with an error body.

## HTTP errors

All errors use one envelope:

```json
{
  "error": {
    "code": "member_already_exists",
    "message": "user usr_01J9 is already a member of this project",
    "details": [
      { "field": "email", "code": "invalid_format", "message": "must be a valid email address" }
    ]
  }
}
```

- `code` is a stable `snake_case` string that clients branch on; it is part of the contract.
- `message` is for developers, may change, and is never parsed.
- `details` lists field errors with a JSON path in `field`; report every invalid field at once, not just the first.
- Never leak stack traces, SQL, internal hostnames, or upstream error text.

## Lists and pagination

- Every list endpoint is paginated from day one.
- Cursor pagination: request `limit` and `cursor`, response `{ "data": [...], "next_cursor": "..." }`; `next_cursor` is absent on the last page.
- Cursors are opaque, signed or encrypted, and tied to the same filters and sort.
- Default `limit` is documented and capped (for example default 50, max 200); over the cap is a `400`, not a silent clamp.
- Stable default order with a unique tiebreaker (`created_at` then `id`).
- Filters are plain query params (`?status=active&created_after=...`); sort is `?sort=created_at` or `?sort=-created_at`.
- No total counts unless cheap and needed; offer them as a separate opt-in.

## Versioning and compatibility

- Major version in the path: `/v1/...`. New major only for breaking changes, and run both until clients move.
- Breaking: removing or renaming a field, endpoint, or enum value, changing a type or meaning, adding a required input, tightening validation, changing defaults or error codes.
- Not breaking: adding optional inputs, new response fields, new endpoints, new enum values (since enums are open).
- Clients ignore unknown fields; servers reject unknown fields in requests so typos fail loudly.
- Deprecate with the `Deprecation` and `Sunset` headers and a changelog entry before removing anything.

## Idempotency and concurrency

- `GET`, `PUT`, `DELETE`, and Merge Patch `PATCH` are idempotent by design and need no key.
- Every other write (`POST` creates and actions) accepts an `Idempotency-Key` header. It is required on endpoints that move money or send to third parties (email, SMS, payments).
- Keys are client-generated UUIDs (v4 or v7), scoped per caller and endpoint.
- Claim the key and do the write in one transaction, so a failed request leaves neither and a retry runs it fresh.
- Store the key with a request fingerprint (method, path, body hash) and the final status and body; replay them for 24 hours with `Idempotent-Replayed: true`.
- Same key with a different fingerprint returns `422` with code `idempotency_key_reused`, not a second write.
- Same key while the first request is still running returns `409` with code `idempotency_key_in_use` and `Retry-After`.
- Requests rejected before the key is claimed (`400`, `401`, `403`, `429`) are not stored.
- Pass the key, or one derived from it, to downstream calls and payment providers so a retry never repeats a side effect there.
- gRPC mutating RPCs take a `request_id` field (UUID) with the same rules (AIP-155).
- Resources return an `ETag`; updates accept `If-Match` and return `412` on mismatch.
- Long work returns `202` with an operation resource (`/v1/operations/{id}`) to poll, not a held connection.

## Retries

These rules cover synchronous HTTP and gRPC calls. Events and webhooks have their own retry rules below.

- Retry only requests that are safe to repeat: idempotent methods, or requests with an `Idempotency-Key`.
- Retry on connection errors, timeouts, `408`, `429`, `502`, `503`, and `504`. Retry `500` only for idempotent methods or requests with an idempotency key. Never retry other `4xx`.
- gRPC retries `UNAVAILABLE` and `RESOURCE_EXHAUSTED`, and `ABORTED` or `DEADLINE_EXCEEDED` only for idempotent calls or calls with a `request_id`.
- Exponential backoff with full jitter: start at 200 ms, double each attempt, cap at 10 s, at most 3 retries.
- `Retry-After` overrides the computed backoff; give up if it exceeds the caller's deadline.
- All attempts share the caller's deadline; never retry past it.
- Every retry of one operation reuses the same `Idempotency-Key`; a new key means a new operation.
- Retry at one layer only, usually the outermost caller, so retries don't multiply across hops.
- Cap retries with a budget (about 10% of requests per client) so an outage doesn't turn into a retry storm.
- Servers send `503` with `Retry-After` when overloaded or in maintenance, and document which endpoints are safe to retry.
- Log each retry with the attempt number and reason.

## Auth and security

- Bearer tokens in the `Authorization` header only; never in URLs or query params.
- Authorize every request on the resource, not just the route; check ownership on every ID in the path and body.
- Rate limit per caller. Every response, success or error, sends `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset` (Unix epoch seconds when the window resets).
- Over the limit returns `429` with `Retry-After` in seconds.
- Limit request body size, header size, list `limit`, and nesting depth; reject an oversized body with `413` and other over-limit input with `400`.
- HTTPS only; HSTS on browser-facing APIs. CORS allows explicit origins, never `*` with credentials.
- Never log tokens, secrets, or personal data; redact in request logs.

## HTTP operations

- Every response carries `X-Request-Id`; accept one from trusted callers or generate it.
- Browser-facing APIs list `X-Request-Id`, `Retry-After`, `Idempotent-Replayed`, and the `X-RateLimit-*` headers in `Access-Control-Expose-Headers` so clients can read them.
- Health endpoints: `/healthz` for liveness (no dependencies), `/readyz` for readiness (checks dependencies).
- Set timeouts on every inbound and outbound call; propagate deadlines downstream.
- Compress large responses (`gzip` or `zstd`) when the client asks.
- `Cache-Control` on every `GET`: `no-store` for private data, explicit max-age otherwise.

## OpenAPI

- OpenAPI 3.1 spec checked in and kept in sync with the code; generate one from the other, never maintain two by hand.
- Every operation has an `operationId`, request and response schemas, error responses, and examples.
- Lint the spec in CI (`redocly lint` or `spectral lint`) and diff it against the last release to catch breaking changes (`oasdiff breaking`).

## gRPC and protobuf

- Proto3 with `buf`; `buf lint` and `buf breaking` against the main branch must pass in CI.
- Packages are versioned: `acme.billing.v1`; one service per file, files named after the package path.
- Follow the Google AIP style: `GetX`, `ListX`, `CreateX`, `UpdateX`, `DeleteX`, with `XRequest`/`XResponse` messages per RPC, never shared or bare types.
- Fields are `snake_case`, enums are `UPPER_SNAKE_CASE` prefixed with the enum name, and value `0` is `<ENUM>_UNSPECIFIED`.
- Never reuse or renumber a field; mark removed fields and names `reserved`.
- Use `optional` when presence matters; use well-known types (`google.protobuf.Timestamp`, `Duration`, `FieldMask`) instead of custom ones.
- Updates take a `FieldMask`; lists use `page_size`, `page_token`, and `next_page_token`.
- Return canonical status codes (`INVALID_ARGUMENT`, `NOT_FOUND`, `ALREADY_EXISTS`, `FAILED_PRECONDITION`, `PERMISSION_DENIED`, `UNAUTHENTICATED`, `RESOURCE_EXHAUSTED`, `UNAVAILABLE`) with `google.rpc.Status` details for field errors.
- Every call has a deadline; servers honor cancellation.
- Streaming only when the data is truly a stream; unary for everything else.

## WebSockets

- Use WebSockets only for two-way or low-latency push; one-way server push is SSE, and everything else is plain HTTP.
- Versioned endpoint like HTTP: `/v1/ws`. Breaking changes to any message type need a new version.
- Auth with a short-lived ticket: the client gets a single-use ticket from an authenticated HTTP endpoint (valid about 30 seconds) and passes it as `?ticket=` on connect. Never put long-lived tokens in the URL.
- Check `Origin` against an allowlist on the upgrade request.
- Re-check authorization on every subscribe and action, not just at connect; close the connection when the session is revoked or expires.

Every frame is a text frame with one JSON envelope:

```json
{
  "type": "message.created",
  "id": "msg_01J9...",
  "data": { }
}
```

- `type` is `snake_case`; client commands are verbs (`subscribe`, `send_message`), server pushes use the event naming above (`message.created`).
- A client command carries a client-generated `id`; the server reply echoes it, so replies can be matched to requests.
- Errors use `type: "error"`, the request `id` if there is one, and the HTTP error shape under `error`: `{ "code", "message", "details" }`.
- Unknown `type` from the client is an error reply, not a dropped connection; clients ignore unknown server `type`s.
- Server pings every 30 seconds and closes connections that miss two pongs; clients reconnect with exponential backoff and jitter.
- Messages can be lost across reconnects: pushes carry a sequence or `occurred_at`, and clients resume with the last one seen or refetch state over HTTP.
- Close with meaningful codes: `1000` normal, `1001` server going away, `1008` policy or auth failure, `1009` message too big, `1011` server error, `4000`-`4999` for app-specific reasons, documented.
- Limit message size, messages per second, subscriptions per connection, and connections per caller; close with `1008` or `1009` when exceeded.
- Bound each connection's outbound queue; drop or close slow consumers instead of buffering without limit.
- On shutdown, send `1001` and let clients reconnect to another instance.

## Events and webhooks

Every event uses one envelope:

```json
{
  "id": "evt_01J9...",
  "type": "invoice.paid",
  "version": 1,
  "occurred_at": "2026-01-01T12:00:00Z",
  "subject": "inv_01J9...",
  "data": { }
}
```

- `type` is `resource.past_tense_verb`; `version` bumps on any breaking change to `data`, and both versions publish until consumers move.
- Events describe facts that happened, not commands.
- Delivery is at least once: consumers dedupe on `id` and must be idempotent.
- No ordering guarantee unless documented per key; include enough state (or `occurred_at` and a sequence) for consumers to drop stale events.
- Keep payloads small; include IDs and the changed fields, and let consumers fetch the rest.
- Schemas are documented and checked in (AsyncAPI or JSON Schema) next to the producer.
- Failed messages retry with exponential backoff and jitter, then go to a dead letter queue with the error attached.

Webhooks add:

- Signed with HMAC-SHA256 over the timestamp and raw body, sent in a header (`Webhook-Signature`); receivers verify with a constant-time compare and reject timestamps older than 5 minutes.
- Receivers respond `2xx` fast and process async; any other status or a timeout is a retry.
- Retries back off over at least 24 hours; endpoints that keep failing get disabled with a notice.
- Support secret rotation with two valid secrets at once.
- Send only to HTTPS URLs and block private and link-local addresses to prevent SSRF.

## Testing

- Contract tests check responses against the spec (OpenAPI, proto, event schema), including error responses.
- Test every documented error `code` and status, not just the happy path.
- Test that replaying an `Idempotency-Key` returns the stored response and makes no second write, including two concurrent requests with the same key.
- Breaking change checks (`oasdiff`, `buf breaking`) run in CI and block the merge.
