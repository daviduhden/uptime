---
name: upptime-secrets-security
description: Audit Upptime secret references, the .upptimerc.yml secrets allowlist, GH_PAT/GitHub App/GITHUB_TOKEN use, Actions permissions, GitHub security features, accidental credential exposure, and safe rotation procedures.
---

# Upptime secrets and security

## Use when

Reviewing credentials, GitHub Actions tokens/permissions, secret allowlists, suspected leaks, or credential rotation.

## Inputs and outcome

Need the relevant sanitized config/workflow and intended integrations. Return names/references and exposure paths only, least-privilege findings, prioritized remediation, and rotation steps. Never request or reveal secret values.

## Procedure

1. Inspect secret names and references in `.upptimerc.yml` and generated workflows; inspect `permissions`, token fallback order, checkout, and action pins. Do not query secret values or copy them to output.
2. Confirm installed behavior in actual workflows and official docs. Here workflows prefer a scoped GitHub App token when configured, then `GH_PAT`, then `github.token`; scopes vary by job. `SECRETS_CONTEXT` is generated and comments direct maintainers to configure the allowlist in `.upptimerc.yml`.
3. Check `.upptimerc.yml` `secrets`: when explicit, it is the complete allowlist for contextual secrets. Validate `$NAME` references against names and allowlist, not values. `GH_PAT` is passed separately and should not be in that list.
4. Search tracked source for likely literal credentials using safe pattern/name checks; avoid printing matching lines or values. Treat webhook URLs and embedded credentials as secrets.
5. Assess least privilege: job-level `permissions`, GitHub App permissions, PAT scope/expiry, event context, fork behavior, action pinning, and whether an integration needs write access. Recommend reduction only with evidence that functionality remains supported.
6. If exposure is suspected, recommend immediate revocation/rotation in the relevant GitHub settings and provider, removal from repository history where appropriate, and audit of use. Do not rotate credentials or modify remote settings without explicit authorization.
7. Document a safe rotation sequence: create replacement with minimum scope; store it as a GitHub Actions secret; update references; verify via authorized controlled operation without logging values; revoke old credential; audit.
8. Audit GitHub security features against actual repo contents and plan constraints. Here GitHub Actions workflows are the only dependency ecosystem; check `.github/dependabot.yml`, `.github/workflows/dependency-review.yml`, `.github/workflows/security.yml`, `.github/SECURITY.md`, `.github/VULNERABILITY_REPORT.yml`, and `.github/ISSUE_TEMPLATE/config.yml`. Verify remote state read-only (Private Vulnerability Reporting, Dependabot alerts/security updates, CodeQL default setup languages, secret scanning/push protection, Actions permission defaults, rulesets) and report administrative commands for the maintainer; never apply them without authorization. Do not add advanced CodeQL configuration while default setup is active; Perl has no CodeQL support and uses native syntax checks. Remote read-only checks must not expose alert details or secret values, and any suspected exposed credential is reported by location/name only with revocation advice.

## Validation and completion

Only names and locations are reported; each reference/allowlist relationship is clear; least-privilege recommendations reflect installed workflows; rotation has an owner/sequence and no values were accessed.

## Common errors and security

- `GITHUB_TOKEN` is constrained by workflow/repository settings; do not assume it can push, deploy, or manage Issues.
- A GitHub App token requires matching repository access and permissions; verify job needs before changing scopes.
- `secrets: []` passes no contextual secret values. Omitted allowlist can enable compatibility auto-detection per installed version; confirm exact behavior.
- After setting `secrets: []`, regenerate Upptime workflows rather than preserving a compatibility-generated `SECRETS_CONTEXT` block. The generated block should contain no secret expressions.
- Secret masking is not a guarantee against transformed values or URLs in logs. Never echo secrets or enable shell tracing around credentials.
- Private vulnerability reports and advisories must stay private until coordinated publication; never put vulnerability details, exploit steps, or alert values in public issues, PRs, CI logs, or docs. This repository has no release tags, so advisories reference commits on `master`; do not publish advisories or request CVEs without authorization.
- `.github/workflows/security.yml` runs zizmor with SARIF upload (category `zizmor`) and native Perl/Ruby syntax checks; its only write permission is job-scoped `security-events: write` with an explanatory comment, and the syntax job skips fork PRs because `perl -c` can execute `BEGIN` blocks. `.github/workflows/dependency-review.yml` uses read-only `contents` and disables license/OpenSSF scorecard checks. Keep action pins immutable and comments on the same line for Dependabot updates.

## Example

If a site uses `url: $PRIVATE_API_URL`, verify that the name exists in the explicit `secrets` allowlist and that the relevant generated workflow passes it. Report only the variable name and workflow path, never its value.

## Maintenance & Continuous Learning

After using this skill to change security configuration or procedures, review it against the installed workflows and resulting token/secret behavior. Update references when allowlists, token fallbacks, permissions, tools, or rotation steps change; incorporate reusable findings and correct inaccurate assumptions. Keep examples free of real secret values and remove run-specific detail. Validate references, frontmatter, and the repository knowledge gate, then report synchronization status.
