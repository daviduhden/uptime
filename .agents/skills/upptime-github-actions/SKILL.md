---
name: upptime-github-actions
description: Review and troubleshoot this repository's Upptime GitHub Actions workflows and repository-owned security workflows, including manual runtime checks, pull-request checks, failed runs, permissions, generated data, setup, and Pages-related build jobs.
---

# Upptime GitHub Actions

## Use when

An Upptime workflow fails, schedules behave unexpectedly, generated data is stale, or workflow permissions/dependencies need review.

## Inputs and outcome

Need workflow/run name, run URL or sanitized logs, approximate time, and recent relevant changes. Return the workflow path/job/step, evidence-based cause or ranked hypotheses, safe remediation, and whether files are template-generated.

## Procedure

1. Inspect `.github/workflows/` and `git status`; read workflow headers, version/action pins, triggers, concurrency, permissions, and referenced configuration.
2. This repository's Upptime workflow headers identify v1.46.5 and the monitor action is pinned to that release. Runtime workflows are template-generated. Custom repository-owned workflows are `agent-knowledge-validation.yml` (manual dispatch), `dependency-review.yml` (pull requests, `actions/dependency-review-action` v5.0.1), and `security.yml` (pull requests, pushes to `main`, weekly schedule, and manual dispatch; `zizmorcore/zizmor-action` v0.9.2 with zizmor 1.33.1). The generated workflows pin `actions/checkout` v7.0.1, `actions/create-github-app-token` v3.5.0, `actions/setup-node` v7.2.0, and `upptime/uptime-monitor` v1.46.5 by immutable commit SHA; `upptime/updates` v1.0.1 and `peaceiris/actions-gh-pages` v4.1.0 are pinned by SHA as well. Keep the setup job on main and use the runner CLI to dispatch graphs with a direct generation fallback. `.templaterc.json` includes `.github/**/*`; when assessing upgrades, verify how custom security/validation files survive template sync rather than assuming glob semantics. Prefer `.upptimerc.yml` for Upptime behavior.
3. Inspect supplied or authorized run logs by step. Check YAML/workflow validation failures, checkout/token permissions, action pin/availability, monitor command failures, commit/push errors, and Pages deploy output separately.
4. Compare workflow purpose and triggers: `uptime.yml` checks endpoint status and can manage Issues (every 5 minutes); `response-time.yml` measures response time (daily 23:00 UTC); `graphs.yml` generates graphs (daily 00:00 UTC); `summary.yml` regenerates `history/summary.json` and README (daily 00:00 UTC); `site.yml` builds/deploys Pages (daily 01:00 UTC and `assets/**` pushes on `main`); `setup.yml` seeds configuration and has broader permissions (manual-only); `updates.yml` syncs template code (manual-only to avoid unattended rewrites). These five monitoring/status workflows also accept their `repository_dispatch` types and `workflow_dispatch`; `setup.yml` and `updates.yml` accept only `workflow_dispatch`. Repository-owned dependency-review and security workflows intentionally run on pull requests; `security.yml` also runs on `main` pushes and a weekly schedule. Do not change runtime triggers or cadence without explicit authorization.
5. Confirm conclusions against actual triggers and permissions; do not infer a run for `setup.yml`/`updates.yml` or for any workflow lacking the matching schedule. Each generated workflow and custom workflow declares `permissions: {}` at workflow level and only job-level permissions it needs, with an explanatory comment for write permissions (zizmor pedantic/auditor checks `undocumented-permissions`). `zizmor` 1.33.1 must remain clean in regular, pedantic and auditor modes; `security.yml` uploads zizmor SARIF with category `zizmor` and requires `security-events: write` plus `contents: read`. CodeQL default setup is enabled remotely for `actions` and `ruby`; do not add `.github/workflows/codeql.yml` or a CodeQL config file while default setup is active. The inline `secrets-outside-env` and `artipacked` exceptions are intentional Upptime requirements and require coordinated remote-settings/template changes before removal. `.upptimerc.yml` has `secrets: []`, so generated workflows use `SECRETS_CONTEXT: '{}'`. Keep the checkout version comment exactly `# v7.0.1` and put the `artipacked` ignore on the following `with:` line, otherwise `ref-version-mismatch` reports the pin as undocumented.
6. Recommend the smallest fix. If a runtime workflow edit is necessary, explain overwrite risk and propose how to preserve/document it. Do not change production cadence or permissions without evidence and reviewed justification.
7. Validate statically with available tools (`yamllint`, `actionlint`, zizmor in regular/pedantic/auditor modes, Ruby/Psych YAML validation, Perl/Ruby syntax checks); do not dispatch a production workflow as a test without explicit authorization.

Keep the private-key guard on all seven token steps. Workflows that supply a private key do not need the `id-token: write` permission for the optional OIDC mode introduced in v3.5.0.

Verify the site job guard for every event and check out the event SHA. Template updates must preserve this local customization. The workflow policy test checks both the deployment boundary and the empty contextual secret mapping.

Keep the security push filter aligned with the default branch (`main`). GitHub Pages publishes from `gh-pages`, which must remain separate from the monitoring data branch.

## Validation and completion

Failure is tied to a specific log/config fact or marked as a hypothesis; generated/custom ownership is identified; permission changes have a least-privilege rationale; no remote run or setting was changed without authorization.

## Common errors and security

- Setup workflow failures can relate to incorrect `owner`/`repo`, configuration syntax, token scope, or template sync; distinguish evidence.
- Push failures may depend on GitHub App token, `GH_PAT`, or `GITHUB_TOKEN` configuration and repository settings; never reveal credentials.
- `SECRETS_CONTEXT` is generated from the `.upptimerc.yml` secret allowlist; with `secrets: []` it must be `'{}'`. If secrets are later allowlisted, regenerate Upptime workflows rather than preserving hand-edited compatibility blocks, and never reveal secret values.
- Avoid broadening job permissions to “fix” an unexplained failure. Keep action pins and identify supply-chain changes explicitly.
- `.github/dependabot.yml` tracks the `github-actions` ecosystem only (weekly, grouped minor/patch, 7-day cooldown, limit 5 PRs); it does not enable alerts or security updates. Dependabot alerts ignore SHA-pinned actions (no semantic version tag), so zizmor/dependency review and version-update PRs are important.

## Example

For a failed `Graphs CI` run, inspect its “Generate graphs” log and token/checkout errors. The workflow is generated, so prefer an official config correction; only propose direct workflow customization with a reproducible maintenance plan.

For the manual `Agent Knowledge Validation`, inspect `scripts/validate-agent-knowledge.pl` and `scripts/validate-upptime-yaml.rb` using the worktree scope. The shared validator uses core Perl modules; the separate UPT001 step uses Ruby/Psych for all checked-out YAML and permits `Date`/`Time` values used by generated history files. It requires a substantive changed instruction/skill file, checks maintenance headings and relative links, and cannot assess semantic relevance.

## Maintenance & Continuous Learning

After using this skill to change a workflow or its operating procedure, review it against the resulting workflow files and behavior. Update version markers, ownership assumptions, schedule/permission guidance, tools, examples, and validation steps when they change. Add reusable failure evidence, correct inaccurate instructions, and exclude run-specific details. Validate frontmatter, workflow references, and the repository knowledge gate; report synchronization status.
