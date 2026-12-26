# Security Policy

## Project status

Nexus Business Intelligence is an actively developed engineering project. It is deployed, but it is not yet a production-hardened CRM. Do not process sensitive production customer data until the remaining items in [the production checklist](docs/PRODUCTION_CHECKLIST.md) are complete.

## Current security controls

- Organization-scoped PostgreSQL Row Level Security on application tables.
- Composite foreign keys to keep related records inside one organization.
- Private-schema security-definer helpers and invoker-only public RPC wrappers.
- No direct table privileges for the anonymous API role.
- Restricted execution of the timestamp trigger function.
- JWT verification enabled for the workspace invitation Edge Function.
- 33 pgTAP assertions plus transactional smoke tests for tenant isolation, audit capture, and invitation acceptance.

These controls reduce risk but do not replace a full application security review or end-to-end testing across all roles.

## Remaining production work

- Enable leaked-password protection in Supabase Auth.
- Reduce production OTP expiry to one hour or less (15 minutes is the target).
- Configure production SMTP and verify redirect allowlists.
- Complete role-based end-to-end tests and backup/restore validation.
- Add monitoring, alerting, and incident-response procedures.

## Reporting a vulnerability

Please do not publish exploitable vulnerability details, credentials, personal data, or proof-of-concept payloads in a public issue.

Use GitHub's private vulnerability reporting feature for this repository if enabled. Otherwise, contact the repository maintainer through the private contact method available on the GitHub profile and include:
- A concise description of the affected component.
- The impact and conditions required to reproduce the issue.
- A minimal proof of concept, with secrets and personal data removed.
- Any suggested mitigation, if known.

Do not test against systems or data you do not own or have explicit permission to assess.

## Safe handling

Never commit API keys, access tokens, private keys, database passwords, production data, or unredacted logs. Rotate any credential that may have been exposed.
