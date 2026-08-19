# Staff Authentication

The Staff Dashboard and Reports & Analytics module require an authenticated staff session. Customer ticketing and the sanitized public queue display remain accessible without signing in.

## Academic demonstration credentials

Staff account:

```text
Username: mary.staff
Password: Staff@2026
```

Administrator account:

```text
Username: admin
Password: Admin@2026
```

These are prototype demonstration credentials and must be changed before any real deployment.

## Security behavior

- Passwords are stored as salted `scrypt` hashes, never as plain text.
- A successful login creates a cryptographically random session token.
- Sessions expire after eight hours or when staff sign out.
- Dashboard, staff, counter, queue-action, and reporting endpoints require a bearer token.
- The public display uses a separate endpoint that does not return customer names or staff analytics.
- Queue actions continue to be recorded in `queue_events`.

## Authentication endpoints

- `POST /api/auth/login`
- `POST /api/auth/register`
- `POST /api/auth/forgot-password`
- `POST /api/auth/reset-password`
- `GET /api/auth/me`
- `POST /api/auth/logout`

## Staff registration

Staff members can create individual accounts from `/register`. Usernames and email addresses must be unique. Passwords require at least eight characters with uppercase, lowercase, and numeric characters. Each password field includes a Show/Hide control.

## Password recovery

The recovery form verifies the registered username and email, then creates a cryptographically random one-time token. The token expires after 15 minutes and is deleted immediately after a successful reset.

Because this academic prototype has no email/SMS provider, the token is displayed in the development interface. A production system must deliver it through a verified email or SMS channel. Production staff registration should also use administrator approval rather than unrestricted self-registration.

Verification account created during testing: `james.staff`.

## Resetting academic passwords

```powershell
cd backend
npm run seed-passwords
```
