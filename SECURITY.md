# Security Policy

## Scope

SpendWise is an offline, on-device iOS reference application. It has **no
backend**, no user accounts, and no network calls — the only "remote" layer is
a fake service that decodes bundled JSON. All data lives in a local SwiftData
store on the device.

Because of this, the app collects and transmits **no personal data**. There is
no telemetry, analytics, or third-party SDK.

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | ✅        |

## Reporting a Vulnerability

If you discover a security issue (for example, a way local data could be
exposed, or an unsafe assumption in the persistence layer), please report it
privately rather than opening a public issue:

- Use GitHub's **"Report a vulnerability"** (Security → Advisories) on the
  repository, or
- Contact the maintainers directly.

Please include:

- A description of the issue and its potential impact.
- Steps to reproduce (a failing test or sample data is ideal).
- The affected version / commit.

We aim to acknowledge reports promptly and will keep you updated on the fix.
Thank you for helping keep the project safe.
