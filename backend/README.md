# Pinyata Dart Backend

Independent Dart REST API for the Pinyata Flutter app. This package implements the complete master architecture specification from `../backend.txt`.

## Architecture & Technology Stack

- **Pattern**: Modular Monolith, Clean Architecture & Domain-Driven Design (Presentation, Application, Domain, Infrastructure).
- **Language**: Dart (SDK >=3.9.0).
- **Web Framework**: Shelf & Shelf Router.
- **Database**: Cloud Firestore (Sole persistent backend database; no SQL/Postgres).
- **Authentication**: Firebase Authentication with server-side ID Token (`checkRevoked: true`) and App Check verification.
- **Cache & Rate Limiting**: Redis (Distributed token bucket / rate limiter; strictly not authoritative for financial/game data).
- **Resilience & Fault Tolerance**:
  - `ProviderCircuitBreaker`: Failure threshold (5 errors) and cooldown state transitions (`closed`, `open`, `halfOpen`) isolating PayTR, Google Play, and Apple IAP.
  - `PayTrSecurity`: HMAC-SHA256 signature calculation and callback validation.
  - `OutboxWorker`: Processes pending domain events and dispatches asynchronous notifications.
  - `ReconciliationWorker`: Reconciles timed-out payments and maintains consistency with external providers.
- **CQRS Read Model**: Denormalized dashboard endpoint for aggregated atomic client reads.
- **Offline First Synchronization**: Idempotent batch event sync (`/v1/sync/events`) reconciling client Drift database with backend Firestore state.
- **Saga Pattern**: `PaymentSaga` state machine with transactional compensation logic.

---

## Complete API Surface

### 1. System & Authentication
- `GET /healthz` — Process liveness.
- `GET /readyz` — Firestore and Redis readiness check.
- `GET /v1/auth/me` — Verified Firebase identity from the bearer token.
- `POST /v1/auth/logout` — API session logout acknowledgement.

### 2. Player Profile, Settings & Dashboard (`/v1/players`)
- `GET /v1/players/dashboard` — **CQRS Read Model**: Profile, Diamond wallet, Egg progress, Milestone rewards, unread notifications, and active order counts in a single unified payload.
- `POST /v1/players/register` — Idempotently registers a player profile (`displayName`, `ageGroup`, `toyPreferences`, `avatarId`).
- `GET /v1/players/me` — Read the authenticated player's profile.
- `PATCH /v1/players/me` — Update player profile details.
- `GET /v1/players/me/settings` & `PATCH /v1/players/me/settings` — Sound, music, notification preferences.

### 3. Egg & Game Progress (`/v1/eggs`, `/v1/collections`)
- `GET /v1/eggs/config` — 7 egg types and 6 difficulty tiers configuration.
- `GET /v1/eggs/active` — Active egg progress for the user.
- `GET /v1/eggs/progress` — Summary of broken eggs, current cycle, and active egg.
- `POST /v1/eggs/<eggId>/tap` — Server-side tap verification and progressive crack stages.
- `POST /v1/eggs/<eggId>/complete` — Atomically completes broken egg, advances the 100-egg cycle, and updates 81-province collection.
- `GET /v1/collections` — 81-province collection progress.

### 4. Offline Synchronization (`/v1/sync`)
- `POST /v1/sync/events` — Batch processes offline events logged by Drift, prevents duplicates with Firestore inbox, and returns authoritative state.

### 5. Puzzle Management (`/v1/puzzles`)
- `GET /v1/puzzles/next` — Returns age-appropriate puzzle questions (Math, Wordle, Letter Scramble, Multiple Choice) with secret answers sanitized.
- `POST /v1/puzzles/sessions` — Initiates an authenticated puzzle session with max attempts.
- `POST /v1/puzzles/sessions/<sessionId>/answer` — Verifies answers server-side; manages attempt limits.
- `POST /v1/puzzles/sessions/<sessionId>/complete` — Session completion result and diamond rewards.

### 6. Economy & Diamonds (`/v1/diamonds`)
- `GET /v1/diamonds/balance` — Reads current diamond wallet (25 initial grant).
- `GET /v1/diamonds/ledger` — Immutable transaction ledger history (`initial_grant`, `reward_ad_5`, `iap_purchase`, `retry_game_3`, `toy_unlock`).
- `POST /v1/diamonds/spend` — Atomically deducts diamonds inside a Firestore transaction.
- `POST /v1/diamonds/reward` — Atomically credits diamonds.

### 7. Reward Milestone Claims (`/v1/rewards`)
- `POST /v1/rewards/validate` — Validates milestones (1 toy area unlock for every 10 eggs; 1 free toy order for every 100 eggs).
- `GET /v1/rewards/claims` — Lists claimed rewards.
- `POST /v1/rewards/claim` — Atomically claims a milestone reward inside a Firestore transaction.

### 8. Toy Catalog (`/v1/toys`)
- `GET /v1/toys/shelves` — Lists the 10 shelves and categories.
- `GET /v1/toys/areas` — Lists the 100 toy areas (10 areas per shelf).
- `GET /v1/toys/progress` — Player's unlocked area IDs and progress.
- `GET /v1/toys` — Paginated and filterable toy catalog (by shelf or area).
- `GET /v1/toys/<toyId>` — Detailed toy document.

### 9. Order Management (`/v1/orders`)
- `POST /v1/orders/preview` — Calculates subtotal, discounts, shipping fees, and supports 100-egg free toy orders.
- `POST /v1/orders` — Atomically places a toy order with immutable snapshots, verifies/fulfills 100-egg reward claims, and decrements stock in `inventory/{toyId}`.
- `GET /v1/orders` — Lists authenticated user's order history.
- `GET /v1/orders/<orderId>` — Order details and status.
- `GET /v1/orders/<orderId>/summary` — Order summary.
- `GET /v1/orders/<orderId>/tracking` — Shipping and carrier tracking details.

### 10. Payment & Saga Infrastructure (`/v1/payments`)
- `POST /v1/payments` — Creates payment and initiates a `PaymentSaga` state machine behind provider Circuit Breakers.
- `GET /v1/payments/<paymentId>/status` — Payment and Saga execution status.
- `POST /v1/payments/paytr/callback` — Webhook for PayTR HMAC-SHA256 signature verification, Transactional Inbox logging, and Outbox event creation.
- `POST /v1/payments/google-play/verify` — Google Play billing verification and diamond entitlement fulfillment.
- `POST /v1/payments/apple/verify` — Apple IAP receipt verification and diamond entitlement fulfillment.

### 11. Subscriptions (`/v1/subscriptions`)
- `GET /v1/subscriptions/me` — Read active subscription details and `isPremium` status.
- `POST /v1/subscriptions/verify` — Verifies store receipt and activates monthly/yearly VIP access.
- `POST /v1/subscriptions/restore` — Restores previous purchases across devices.
- `POST /v1/subscriptions/cancel` — Cancels auto-renewal.

### 12. Advertisements & SSV (`/v1/ads`)
- `GET /v1/ads/config` — Returns ad display rules and frequency capping (banners and interstitials disabled for VIP premium subscribers).
- `POST /v1/ads/reward/verify` — Verifies rewarded video completion and credits 5 diamonds.

### 13. In-App Notifications (`/v1/notifications`)
- `GET /v1/notifications` — List user notifications (order updates, milestone rewards, unlocked areas).
- `PATCH /v1/notifications/<id>/read` — Mark notification as read.

### 14. Privacy & KVKK (`/v1/privacy`)
- `GET /v1/privacy/notices` — Legal notices and KVKK disclosure texts.
- `POST /v1/privacy/acknowledgements` — Idempotent notice acknowledgement records.
- `POST /v1/privacy/consents` — User explicit consents.
- `POST /v1/privacy/requests` — User KVKK inquiries and data rectification requests.
- `POST /v1/privacy/data-deletion` — Account and data deletion requests.

---

## Seed Database (Initial Setup)

To seed initial egg configurations, 81 provinces, 10 shelves, 100 areas, and question pools:

```bash
cd backend
dart run bin/seed_database.dart
```

## Run Locally

```bash
cd backend
dart pub get
dart run bin/server.dart
```
