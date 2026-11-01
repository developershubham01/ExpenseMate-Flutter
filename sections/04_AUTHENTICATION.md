# Authentication

## Screens
- Login: email, password, show/hide, forgot password.
- Registration: name, email, password, confirm password, terms consent.
- Password reset: email and neutral confirmation.
- Email verification state.

## Validation
- Trim email; validate format.
- Enforce server-supported password policy.
- Never reveal whether an email is registered in reset confirmation.
- Disable submit while request is running.
- Show actionable errors and preserve safe form values.

## Security
Use Supabase Auth. Auth state drives router. Do not store plaintext passwords. Support sign out and session expiry.
