# FitPal Flutter and Backend Integration — Verified Work

Audit date: 2026-11-28. `todos.md` contains the integration request; `TODO.md` did not exist. This file tracks the audited implementation backlog. Existing `todos.md` is preserved.

## Completed and verified before this pass

- [x] Flutter signup/login use the backend; tokens are stored in platform secure storage and added to protected Dio requests.
- [x] Refresh-token retry is implemented in the shared API client.
- [x] Backend contracts are available under `/api/v1`; see the backend README/OpenAPI.
- [x] Flutter routes/screens and Riverpod repository architecture were audited.

## Verified remaining integrations

- [ ] **API configuration:** `.env.example` still uses a placeholder API URL. Keep the URL configurable and document emulator/device values; do not assume a device can reach `localhost`.
- [ ] **Account recovery:** the Flutter forgot-password screen has no corresponding backend recovery endpoint.
- [ ] **Profile and dashboard:** backend `GET/PUT /profile/me` and `GET /profile/me/progress` exist, but Flutter dashboard data is fabricated from auth identity/defaults and progress is mocked. Add profile loading/editing and only show values backed by actual data.
- [ ] **Workout plans/session:** backend generate/list/read/delete/complete endpoints exist, but the Flutter workout repository is mock-only and its model fields do not match the backend snake_case response. Connect listing/generation, selection, and session completion.
- [ ] **Nutrition plans and food diary:** backend generate/list plan endpoints exist, but the current screen logs individual foods and there are no backend food-log routes/models. Add the smallest authenticated persistence API needed by the existing add/list flow, then connect it. Keep AI plan generation visibly separate from food logging.
- [ ] **Progress history:** backend only returns aggregate completed-workout totals; Flutter weight history and weekly activity are mocked. Add/consume a real workout-history summary and weight history only with a verified backend contract; do not preserve the current hard-coded chart values.
- [ ] **Water intake:** dashboard water increments are in-memory only and no backend route exists. Add authenticated persistence if keeping the existing daily water action connected across sessions/devices.
- [ ] **AI coach:** Flutter uses scripted mock replies; connect to `POST /api/v1/chat`, map source metadata, and display network/service errors. Live replies require backend Ollama and xAI configuration.
- [ ] **Admin document ingestion:** backend has an admin-only multipart endpoint, but the Flutter app has no admin document-upload screen. Leave backend-only unless an admin UI is explicitly part of this app's scope.
- [ ] **Profile prerequisites:** workout generation requires age, fitness goal, experience, and activity level; nutrition generation also requires height and weight. Flutter signup/onboarding currently collects none of these. Add a minimal profile completion/edit flow before offering generation.
- [ ] **Verification:** add repository/model tests using mocked HTTP; run Flutter analyze/tests and backend targeted tests after each integration. Live end-to-end tests depend on reachable API, Supabase Auth/database, Ollama, and xAI configuration.

## Implementation order

1. Shared API endpoint constants and API error handling, then profile completion/load.
2. Workouts: response models, list/generate, session completion, progress summary.
3. Nutrition: backend food-log contract/migration/tests, then Flutter diary and dashboard totals.
4. Weight and water persistence contracts, then Flutter progress/dashboard.
5. Chat request/response and error/loading handling.
6. Account recovery endpoint and Flutter form.
7. Configuration guidance, final checks, and mark only tested items complete.
