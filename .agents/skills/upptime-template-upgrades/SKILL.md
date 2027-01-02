---
name: upptime-template-upgrades
description: Plan and review official Upptime template or monitor upgrades, identify installed versions and generated/custom files, assess conflicts and compatibility, and prepare rollback and validation steps.
---

# Upptime template upgrades

## Use when

The user asks to upgrade Upptime, review template synchronization, compare upstream changes, or resolve an upgrade conflict.

## Inputs and outcome

Need intended target/revision if known and whether update should be planned or applied. Return installed version evidence, upstream changes relevant to this instance, generated/custom conflict map, staged plan, rollback, and validation. Do not execute upgrade without explicit authorization.

## Procedure

1. Identify installed revision from workflow headers/action pins, repository metadata, and `.templaterc.json`; distinguish template version from monitor action version. Here headers currently show Upptime v1.46.5, monitor action v1.46.5, and updates action v1.0.1. The workflows keep the generated structure but pin newer action releases than the upstream template: checkout v7.0.1, create-github-app-token v3.5.0, and setup-node v7.2.0. A template resync must not downgrade those pins.
2. Inspect template scope (`.templaterc.json` currently `.github/**/*`), source configuration, local customizations, and worktree state. This repository has custom repository-owned files under `.github/`: `SECURITY.md`, `VULNERABILITY_REPORT.yml`, `dependabot.yml`, `workflows/agent-knowledge-validation.yml` (manual dispatch), `workflows/dependency-review.yml` (pull requests), and `workflows/security.yml` (pull requests, pushes to `main`, weekly schedule, manual dispatch). Verify actual synchronization behavior for custom paths rather than assuming how the glob treats files absent upstream. Preserve uncommitted work and these security files.
3. Consult official release/template notes or compare against the official upstream for the requested target. Use primary official sources; do not assume all upstream files exist locally.
4. Retain the main-branch guards and checkout rules in both Pages publishers. Run the workflow policy test in CI to catch overwritten local changes. Classify changes: generated workflow/template files, maintained source config, custom assets/docs/security files, runtime-generated history/API/graphs/README status. Identify overwritten files and semantic changes to options, token flow, permissions, triggers, runtime, or Pages. Preserve the repository trigger policy: monitoring/status runtime workflows (`uptime.yml`, `response-time.yml`, `graphs.yml`, `summary.yml`, `site.yml`) keep their upstream schedules and dispatch triggers; `setup.yml` and `updates.yml` stay manual-only (`workflow_dispatch`); repository-owned security workflows intentionally use pull_request/push/schedule triggers. Preserve `secrets: []`/`SECRETS_CONTEXT: '{}'`, shortened zizmor exception comments, timeout limits, action pins (`site.yml` keeps the `[skip ci]` head-commit guard for its push trigger), and `security-events: write` justification unless a reviewed remote/template change replaces them.
5. Prepare a minimal update plan with pre-update commit/revision, file-by-file conflict handling, safe static validation, post-update observability, and rollback via reverting the update commit. Keep generated data untouched unless the upgrade procedure explicitly regenerates it.
6. Apply only when explicitly authorized. Never run the update workflow or sync remote template as an implicit test.
7. Revalidate installed instructions/skills and their claims against the resulting version; remove stale version-specific statements or document verified behavior.

## Validation and completion

Versions are evidenced, upstream claims are linked or clearly scoped, generated/custom conflicts are listed, rollback is practical, and no remote update was triggered without authorization.

## Common errors and security

- Template sync scope can overwrite workflows or custom security files; `.templaterc.json` is consequential. New custom files under `.github/` may need explicit preservation during sync.
- A changed action pin may change behavior independently of template version.
- Workflow updates can change write permissions, Issues behavior, triggers, or secret forwarding; review each as operationally significant.
- Never reveal credentials from workflow config/logs or assume an update preserves secrets/settings.

## Example

Before accepting a workflow update, compare its version header and pinned action SHA with the target official template, inspect changes to `permissions` and token fallback, confirm `.upptimerc.yml` remains compatible, then run static validation. Do not invoke `Updates CI` to validate a draft.

## Maintenance & Continuous Learning

After using this skill to change template-managed files or upgrade procedures, review its version and ownership claims against the resulting repository. Update source/generated-file boundaries, sync scope, conflict handling, rollback, tools, examples, and validation when they change. Incorporate reusable compatibility findings, correct stale guidance, and leave out one-off upgrade details. Validate references, frontmatter, and the repository knowledge gate; report synchronization status.
