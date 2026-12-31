# Authentication API Review

## Current contract

The authentication module is generic at its domain boundary:

- `UserEntity` carries app-specific attributes through `customData`.
- `AuthRepository` is the application-facing contract.
- `AuthRemoteDataSource` is an injectable backend adapter.
- `AuthController` owns view state and can be supplied by the host app.
- `AuthScreen` and `AuthView` expose flow flags and button overrides.

The data models and mock data source remain exported for 1.x compatibility and
for package examples. Applications with a real backend should provide their
own `AuthRemoteDataSource` and `AuthRepository` implementation.

## Lifecycle correction

`AuthScreen` no longer creates a throwaway `AuthController` inside `build`.
When no controller is supplied, `AuthView` creates exactly one local controller
and disposes it with the view. Since 2.2.1 that controller refuses every request;
before, it used the mock data source and accepted any credentials. When a controller is supplied, ownership stays
with the caller.

This prevents duplicate listeners, unnecessary allocations, and state updates
being sent to a controller different from the one rendering the forms.

## Localized feedback

Since 2.2.1 the controller reports each outcome as an `AuthFeedback` value with an
optional `feedbackDetail`, and `AuthView` translates it. `successMessage` keeps the
English text for existing integrations. Errors thrown by your repository are shown
as they are, so throw messages that are already localized.
