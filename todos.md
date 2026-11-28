
# FitPal — Complete Flutter ↔ Backend Integration

The FitPal backend is complete, and some Flutter implementation tasks have already been performed. Your task is to inspect the existing Flutter project and finish connecting all frontend features to the backend.

## 1. Inspect before changing anything
- Read the existing Flutter project structure, `TODO.md`, README, and any previous implementation notes.
- Inspect the backend API routes, request/response schemas, authentication requirements, and error responses.
- Review the existing Flutter screens, models, services, state management, and navigation.
- Identify what is already implemented, what is partially implemented, and what is missing.
- Do not recreate completed work or assume endpoint names or payload formats. Verify them from the backend.

## 2. Preserve the existing app
- Keep the current UI, layout, styling, navigation, and user experience.
- Do not redesign screens or replace working components without a clear technical reason.
- Keep the existing Flutter architecture and state-management approach unless it is broken or unsuitable.
- Do not modify backend behavior unless a genuine integration blocker is found. If one is found, document it and explain the smallest necessary change.

## 3. Connect every feature
For each screen and user action:
- Identify the backend endpoint it requires.
- Implement or reuse the appropriate API service method.
- Connect the screen to real backend data instead of placeholder or static data where an API exists.
- Map request and response JSON to the correct Dart models.
- Handle loading, success, empty, and error states.
- Validate user input before sending requests.
- Ensure buttons, forms, navigation actions, and refresh actions perform their intended behavior.
- Avoid duplicate API calls and unnecessary state updates.

## 4. Authentication and configuration
- Use the existing authentication flow and attach the required access token to protected API requests.
- Handle expired or invalid sessions appropriately.
- Keep API base URLs and other environment-specific configuration outside the source code, using the project's existing configuration approach.
- Never place secrets, database credentials, or private AI API keys in the Flutter app.
- Verify the correct base URL for Android emulator, physical device, and any other configured target. Do not assume `localhost` works on an Android emulator.

## 5. Integration quality
- Use a shared API client where appropriate, including consistent headers, authentication, timeout handling, and error parsing.
- Keep API logic out of UI widgets where the existing architecture supports separation.
- Handle network failures gracefully and show useful user-facing messages.
- Ensure the app does not crash when the backend returns null, empty, or unexpected-but-valid data.
- Do not leave TODOs, mock responses, or hardcoded sample data in features that should use the backend.

## 6. Verify the integration
- Run Flutter analysis and tests.
- Test every connected feature against the actual backend when it is available.
- Verify authentication, request payloads, response parsing, and error handling.
- Do not claim an endpoint or feature works unless it has been tested. Clearly identify anything blocked by missing credentials, unavailable services, or backend inconsistencies.

## 7. Track and report progress
- Update `TODO.md` as you work.
- Work incrementally, completing and verifying one feature at a time.
- At the end, provide a summary of:
    1. Features successfully connected
    2. Files created or modified
    3. Tests and checks performed, with their results
    4. Remaining issues or blockers
    5. Any manual steps I must perform

Start by auditing the current Flutter project and backend contract. Then continue automatically through the integration tasks, stopping only if you need information or access that I must provide.
