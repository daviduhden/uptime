# Security Policy

This repository is the Upptime instance for `uhden.dev`, `handbook.uhden.dev`,
`smp.uhden.dev`, and `xftp.uhden.dev` (`daviduhden/uptime`). It contains monitoring configuration, GitHub Actions
workflows, local validation scripts, and generated status data. The repository
does not publish tagged releases or release artifacts; security fixes are
applied to the default branch, `master`.

## Supported Versions

This project does not publish versioned releases or maintain release branches.
Security fixes are made on the default branch, `master`. No older branches or
tags receive separate security updates. Generated data in `history/`, `api/`,
`graphs/`, and the generated README status table is refreshed by Upptime and is
not separately supported.

## Scope

In scope:

- GitHub Actions workflows, agent instructions, skills, and issue templates
  under `.github/`.
- The Upptime configuration in `.upptimerc.yml` and repository-owned scripts and
  tests in `scripts/` and `tests/`.
- Automation and publication logic for the status website, including the
  deployment workflow and its use of repository credentials.

Out of scope:

- Vulnerabilities in the monitored sites or their infrastructure (`uhden.dev`,
  `handbook.uhden.dev`, `smp.uhden.dev`, and `xftp.uhden.dev`). Report those to
  the owners of those services.
- Vulnerabilities in the upstream Upptime engine or GitHub Actions
  dependencies. Report those to the upstream maintainers. You may also report
  privately here if this repository's configuration or pinned workflow usage
  needs to change to mitigate the issue.

## Reporting a Vulnerability

GitHub Private Vulnerability Reporting (PVR) is enabled for this repository and
is the preferred private channel:

<https://github.com/daviduhden/uptime/security/advisories/new>

Do not report security vulnerabilities through public issues, pull requests,
discussions, commits, or other public channels. Public disclosure before a
coordinated advisory can put users and repository automation at risk. If the
private form is unavailable, open a public issue that only asks for an
alternative private contact method and contains no vulnerability details.

A useful report should include:

- A concise summary of the vulnerability and its potential security impact.
- The affected files, workflow, configuration, branch, or commit SHA.
- Reproduction steps or a minimal proof of concept.
- The conditions required to exploit the issue and the realistic impact.
- Any suggested mitigation or remediation idea.
- Any disclosure plans or coordination constraints.

Do not include live credentials, tokens, private keys, or other secret values
in a report. Describe the credential type and location instead. This policy
does not define an email address, response-time guarantee, disclosure deadline,
bug bounty, or reward program.

## Coordinated Disclosure

The maintainer reviews reports privately through GitHub Security Advisories,
validates the issue, and determines the affected components and severity. Fixes
are prepared in a private fork or private branch when appropriate. Disclosure
is coordinated with the reporter and occurs after a fix is available, normally
through a published GitHub Security Advisory. Timing is coordinated case by
case; no fixed response or embargo period is promised. Reporters are credited
in the advisory unless they request otherwise.

Avoid posting technical details, exploit code, or sensitive logs in public
issues, comments, CI run logs, or documentation while an issue is being
investigated.

## Security Advisories and CVE Requests

Published repository advisories are listed at:

<https://github.com/daviduhden/uptime/security/advisories>

Related advisories in the GitHub Advisory Database are available at:

<https://github.com/advisories>

Maintainer handling process:

1. Review the private report and create or update a draft repository security
   advisory with affected commits, affected components, severity, and credits.
2. Reproduce and fix the issue in a temporary private fork or private branch,
   keeping sensitive details out of public issues, comments, logs, and
   documentation.
3. Validate the fix locally with the available checks and review the complete
   diff before merging to `master`.
4. Publish the security advisory when the fix is ready. Request a CVE identifier
   through GitHub's advisory workflow when the issue warrants one and a CVE has
   not already been assigned.
5. Keep the advisory, fix commit, and any release or changelog notes consistent.
   Because this repository has no tagged releases, identify affected and fixed
   commits on `master` rather than inventing version numbers.

Maintainers must not publish advisories, request CVE identifiers, or disclose
sensitive details without authorization.

## Dependencies and Secret Handling

Repository automation depends on GitHub Actions pinned to full commit SHAs,
including upstream Upptime actions and other workflow actions. Dependabot
version updates are configured in `.github/dependabot.yml`, and the GitHub
dependency graph provides an SPDX SBOM for the repository. This repository has
no npm, pip, Bundler, Composer, Maven, Gradle, Cargo, Go modules, NuGet, or
vendored dependency manifests. Report vulnerabilities in third-party actions to
their upstream maintainers, and report privately here when the pinned usage in
this repository needs remediation.

Store credentials as GitHub Actions secrets or repository variables and never
commit them. GitHub secret scanning and push protection are enabled; rotate any
credential that was exposed and follow the repository's safe rotation process.

## References

- [GitHub Private Vulnerability Reporting](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)
- [Coordinated disclosure](https://docs.github.com/en/code-security/concepts/vulnerability-reporting-and-management/coordinated-disclosure)
- [GitHub Security Advisories](https://docs.github.com/en/code-security/security-advisories)
- [GitHub Advisory Database](https://github.com/advisories)
