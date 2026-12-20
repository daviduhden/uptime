# Upptime agent usage

## Agent

**Upptime Maintainer** is the repository specialist for endpoint configuration, incidents, GitHub Actions, secrets and GitHub security features, the public status page, validation, and template upgrades. General repository rules live in [`AGENTS.md`](../AGENTS.md); the GitHub Copilot profile is [`upptime-maintainer.agent.md`](../.github/agents/upptime-maintainer.agent.md). Security configuration inventory and administrator-only procedures live in [`docs/security.md`](security.md).

## Skills

| Skill | Use for |
| --- | --- |
| `upptime-monitoring-config` | Endpoints, HTTP/TCP checks, response rules, secret references |
| `upptime-incident-triage` | Outage evidence, false positives, incident drafts and postmortems |
| `upptime-github-actions` | Workflow failures, manual runs, permissions, generated data and deployment jobs |
| `upptime-status-page` | Branding, themes, CSS, URLs, CNAME/baseUrl and Pages diagnosis |
| `upptime-secrets-security` | Secret allowlists, tokens, permissions, exposure/rotation, GitHub security feature audits (PVR, Dependabot, CodeQL default setup, secret scanning, rulesets) |
| `upptime-validation` | Static config and instruction validation after changes |
| `upptime-template-upgrades` | Version review, template conflicts, upgrade and rollback plans |

Skills are under `.agents/skills/<skill-name>/SKILL.md`. Select the narrowest relevant skill and combine where needed. For example, endpoint edits also use validation; secret edits use security and validation; upgrades use upgrade planning and validation.

## Example requests

- “Añade un endpoint HTTPS para `/health`; devuelve 204. Revisa duplicados y valida el cambio.”
- “`uhden.dev` aparece caído, pero funciona en mi navegador. Analiza las evidencias disponibles y prepara un borrador de incidente; no cambies Issues.”
- “Falla `Uptime CI` en el último paso. Diagnostica el log y dime si el workflow es generado.”
- “Quiero cambiar el tema de la página y comprobar rutas para `status.uhden.dev`.”
- “Audita las referencias a secretos y permisos sin leer ni mostrar valores.”
- “Prepara un plan para actualizar la plantilla de Upptime con rollback; no ejecutes la actualización.”

## Validation procedure

After edits, inspect `git diff --check`, parse YAML/frontmatter with validators already available (`yamllint`, `actionlint`, Ruby/Psych via `scripts/validate-upptime-yaml.rb`), check duplicate endpoint names/slugs and secret references by name, run `perl -c` and `ruby -c` on local scripts, run `zizmor` in regular, pedantic, and auditor modes (zero findings required), and verify valid SARIF output when security workflow changes. Verify relative links and review the final diff for generated files. This repository does not define an application build command. Static validation does not establish endpoint availability, successful deployment, remote security settings, or schema acceptance by the remote Upptime runner. Do not dispatch production workflows or publish as a test.

Every repository change must also include a meaningful update to relevant agent/skill knowledge. The manual `Agent Knowledge Validation` workflow runs `scripts/validate-agent-knowledge.pl --scope worktree` on dispatch. Run it locally for committed comparisons with `perl scripts/validate-agent-knowledge.pl --scope range --base <base-ref> --head <head-ref>`. The shared validator uses core Perl modules; a separate UPT001 step uses Ruby/Psych (available on GitHub's Ubuntu runner) to check the change gate, instruction frontmatter, required maintenance headings, names, relative links, skill references, and all checked-out YAML. It detects obvious empty/cosmetic updates structurally, but reviewers still need to assess semantic relevance. Repository-owned `security.yml` (zizmor SARIF and native script syntax checks) and `dependency-review.yml` (pull requests) are separate from Upptime runtime workflows. Monitoring/status runtime workflows (`uptime.yml`, `response-time.yml`, `graphs.yml`, `summary.yml`, `site.yml`) keep upstream schedules and dispatch triggers; `setup.yml` and `updates.yml` remain manual-only. `.templaterc.json` includes `.github/**/*`, so verify custom security files and workflows during future Upptime template updates and preserve their triggers and pins.

## Repository boundaries and safety

`.upptimerc.yml` is the central configuration. The checked-in Upptime runtime workflows (`uptime.yml`, `response-time.yml`, `graphs.yml`, `summary.yml`, `site.yml`, `setup.yml`, `updates.yml`) identify themselves as template-generated; prefer config changes and treat direct workflow edits as customizations with overwrite risk. The status page reads `history/summary.json`, so newly configured sites require Uptime CI and Summary CI data generation before Static Site CI publishes them. Repository-owned security files (`.github/SECURITY.md`, `.github/VULNERABILITY_REPORT.yml`, `.github/dependabot.yml`, `.github/workflows/security.yml`, `.github/workflows/dependency-review.yml`) are editable but must survive template synchronization. `history/`, `api/`, `graphs/`, and the README status table are generated data. Never expose secret values or private URLs, trigger production effects as tests, or modify real Issues automatically. Changes to monitoring, permissions, triggers, secrets, or publication should include evidence and operational risk. Do not enable advanced CodeQL while default setup is active, publish advisories, request CVEs, or change remote security settings without authorization.
