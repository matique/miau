# Changelog

## 2.0.1 - 2026-12-16
### Corrected
- authorize_controller!: action contains expected value

## 2.0.0 - 2026-12-06

### Breaking
- `authorized?` renamed `allowed?`.

The `authorize?` method has been renamed to `allowed?`
to better distinguish optional permission checks
from enforced authorization.

`allowed?` evaluates a policy and returns a boolean
without raising an exception when access is denied.
It is intended for conditional checks,
such as controlling the visibility of elements in views.

### Added
- Support for multiple authorization conditions.
- Explicit policy and action context.
- Authorization verification.

### Improved
- Generated authorization methods through `miau`.
- Policy method validation.
- Inherited authorization method handling.
- Error handling for invalid policies and actions.

## 1.1.16 - 2025-12-27

- Previous release.
