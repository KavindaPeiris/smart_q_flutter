# Mobile API bridge (required for real login)

Web Smart Q uses **Server Actions + cookies** for login. Mobile needs JSON APIs.

Add to Next.js (example):

```ts
// src/app/api/auth/login-otp/route.ts  — extend existing

// POST { action: 'start', role, email, password }
// → verify password, setPendingLogin, issue OTP, return { ok: true }

// POST { action: 'verify', role, email, otp }
// → verify OTP, createSession, return {
//     ok: true,
//     session: { role, id, name, email, businessId, counterId, ownerId, token }
//   }
```

Also allow CORS for the mobile origin, or use a reverse proxy.

Until that exists, the Flutter app falls back to **demo session** when OTP = `123456`.
