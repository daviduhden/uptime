# Security operations

This repository is an Upptime instance with GitHub Actions workflows, small Perl
and Ruby validation scripts, and no application package manifests. The public
reporting process is in [`.github/SECURITY.md`](../.github/SECURITY.md).

## Versioned security configuration

These files are repository-owned and tracked with the instance:

- `.github/SECURITY.md`: supported scope, private reporting channel, coordinated
  disclosure, advisory handling, and CVE request process.
- `.github/VULNERABILITY_REPORT.yml`: custom Private Vulnerability Reporting
  form that asks for affected components, reproduction details, and impact
  without collecting live secrets.
- `.github/ISSUE_TEMPLATE/config.yml` and
  `.github/ISSUE_TEMPLATE/bug_report.md`: direct security reports to Private
  Vulnerability Reporting while preserving ordinary bug reports.
- `.github/dependabot.yml`: weekly `github-actions` version updates with
  minor/patch grouping, separate major updates, a seven-day cooldown, and a
  limit of five open pull requests. It does not enable Dependabot alerts or
  security updates; those are repository settings.
- `.github/workflows/dependency-review.yml`: reviews dependency changes on pull
  requests and fails the check for high or critical vulnerabilities. License
  enforcement and OpenSSF scorecard lookups are disabled because the project
  has no license policy and should not add unnecessary external lookups.
- `.github/workflows/security.yml`: runs zizmor on pull requests, pushes to
  `main`, a weekly schedule, and manual dispatch, uploading SARIF to code
  scanning with category `zizmor`. It also runs native Perl and Ruby syntax
  checks for scripts that CodeQL does not analyze (Perl); the syntax job skips
  fork pull requests because `perl -c` can execute `BEGIN` blocks.
- `.upptimerc.yml`: `secrets: []`, so generated Upptime workflows set
  `SECRETS_CONTEXT: '{}'` and do not forward repository secret expressions.

Upptime runtime workflows are template-managed. Monitoring and status
workflows (`uptime.yml`, `response-time.yml`, `graphs.yml`, `summary.yml`,
`site.yml`) retain their upstream schedules and dispatch triggers.
The site job only runs on `refs/heads/main` and checks out the commit
that triggered it. Pushes must also change `assets/**`. Keep these local
restrictions when updating the template. The security workflow checks them
without deploying or reading credentials. Manual setup also publishes Pages,
so its job and checkout are restricted to `main`. Setup requests graph
generation through the runner's GitHub CLI and runs the graph generator
directly if dispatch fails.

`setup.yml` and `updates.yml` remain manual-only (`workflow_dispatch`) to avoid
unattended workflow/config rewrites. The dependency review and security
workflows are repository-owned automation and intentionally run on pull
requests.

## GitHub security features and constraints

- **CodeQL and code scanning:** default setup is enabled remotely for the
  `actions` and `ruby` languages with the default query suite and weekly
  schedule. Do not add an advanced CodeQL workflow or codeql configuration file
  while default setup is enabled; they are incompatible. Perl is not an
  officially supported CodeQL language, so the security workflow uses native
  `perl -c` checks rather than an unsupported CodeQL configuration.
- **Dependency graph and SBOM:** GitHub's dependency graph parses workflow
  `uses:` references (including SHA-pinned actions) and exposes an SPDX-2.3
  SBOM through the repository Security tab and the dependency graph SBOM API.
  No generated package manifests are added for this repository.
- **Dependabot:** alerts and security updates are repository settings; the
  versioned `dependabot.yml` only controls version updates. Dependabot does not
  create vulnerability alerts for actions pinned to commit SHAs, so SHA-pinned
  actions rely on Dependabot version updates, dependency review, zizmor, and
  manual advisory review. Dependabot updates the version comment on the same
  line as the SHA pin.
- **Secret scanning and push protection:** enabled remotely, with zero open
  alerts observed during the audit. Secret scanning and push protection should
  remain enabled. `.gitignore` excludes local `site/`, `node_modules/`, and
  `.env` files, and secrets must stay in GitHub Actions secrets or repository
  variables.
- **Artifact attestations, OIDC, checksums, and SLSA:** not applicable while the
  repository publishes no release artifacts, packages, container images, or
  cloud deployments. The Pages deployment publishes generated status content to
  the `gh-pages` branch, not a distributable artifact. Revisit these controls if
  release artifacts are introduced.

## Administrative settings

The following settings require repository administrator action and were not
changed by the local files. Do not run these commands without maintainer
authorization.

### Secret scanning enhancements

In **Settings > Security and quality > Advanced Security > Secret Protection**,
enable **Validity checks** and non-provider patterns, then save. The
non-provider pattern setting can also be changed with the REST API:

```sh
gh api --method PATCH repos/daviduhden/uptime --input - <<'JSON'
{
  "security_and_analysis": {
    "secret_scanning_non_provider_patterns": {
      "status": "enabled"
    }
  }
}
JSON
```

Validity checks verify whether a detected credential is still active by
contacting supported providers; non-provider patterns extend detection to
generic secrets such as private keys and connection strings. Custom secret
scanning patterns are not needed unless the repository introduces a
project-specific credential format that default patterns cannot detect.

### Private Vulnerability Reporting

Private Vulnerability Reporting is enabled remotely. Keep it enabled so the
`SECURITY.md` link and issue-template contact link remain valid. The custom
reporting form is `.github/VULNERABILITY_REPORT.yml`; GitHub falls back to the
default form if the custom form cannot be parsed. The advisory handling,
private fork, publication, and CVE request procedure is in
[`.github/SECURITY.md`](../.github/SECURITY.md). Do not publish an advisory or
request a CVE without maintainer authorization.

### GitHub Actions permissions

Set the default workflow token permission to read-only and disable Actions
approving pull requests:

```sh
gh api --method PUT repos/daviduhden/uptime/actions/permissions/workflow \
  -f default_workflow_permissions=read \
  -F can_approve_pull_request_reviews=false
```

Require full-length SHA pins for actions while keeping the current action
allowlist policy:

```sh
gh api --method PUT repos/daviduhden/uptime/actions/permissions \
  -F enabled=true \
  -f allowed_actions=all \
  -F sha_pinning_required=true
```

Optionally require approval for all external contributors' fork pull requests:

```sh
gh api --method PUT repos/daviduhden/uptime/actions/permissions/fork-pr-contributor-approval \
  -f approval_policy=all_external_contributors
```

A tighter action allowlist can be configured after verifying every current
third-party action (`upptime/*`, `peaceiris/actions-gh-pages`,
`zizmorcore/zizmor-action`, and
`actions/dependency-review-action`) remains permitted.

### Branch protection or repository rulesets

The default branch is `main`. The repository is maintained by a single owner
and Upptime workflows push generated data to `main`, so do not require
approving reviews from another person or block the maintainer's legitimate
publishing path. A minimal ruleset can block deletion and non-fast-forward
updates while allowing the repository admin role to bypass it:

```sh
gh api --method POST repos/daviduhden/uptime/rulesets --input - <<'JSON'
{
  "name": "protect-default-branch",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["~DEFAULT_BRANCH"],
      "exclude": []
    }
  },
  "bypass_actors": [
    {
      "actor_id": 5,
      "actor_type": "RepositoryRole",
      "bypass_mode": "always"
    }
  ],
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" }
  ]
}
JSON
```

If pull request and status-check rules are added later, first confirm the exact
check names and ensure the maintainer and any automation token can satisfy or
bypass them. There are no releases or tags, so release-tag protection is not
needed yet; add a tag ruleset if tagged releases are introduced.

## Validation commands

Run these local checks from the repository root after changing security files:

```sh
ruby scripts/validate-upptime-yaml.rb < <(find . -type f \( -name '*.yml' -o -name '*.yaml' \) -not -path './.git/*' -print0)
yamllint .
actionlint
zizmor .
zizmor --pedantic .
zizmor --persona auditor .
perl scripts/validate-agent-knowledge.pl --scope worktree
prove tests/agent_knowledge_validator/test_validator.pl
```

Local validation does not prove remote settings, workflow execution, or live
endpoint availability. Never print secret values while inspecting alerts or
logs.
