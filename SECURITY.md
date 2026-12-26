# Security Policy

## Project status

Nexus Agency is an actively developed engineering project. It is deployed, but it is not yet production-hardened. Do not process sensitive production customer data until the remaining items in [the production checklist](docs/PRODUCTION_CHECKLIST.md) are complete.

## Current security controls

- Organization-scoped PostgreSQL Row Level Security on application tables.
- Composite foreign keys to keep CRM and project-delivery records inside one organization.
- Private-schema authorization helpers and explicit grants for public RPCs.
- No direct application-table privileges for the anonymous API role.
- Project/task RLS, assignee update boundaries, and database-owned completion timestamps are covered by pgTAP regression tests.
- Privileged project-template RPC execution is disabled for API roles until its UI workflow is shipped and reviewed.
- JWT verification enabled for the workspace invitation Edge Function.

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
