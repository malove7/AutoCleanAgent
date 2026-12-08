# AutoClean Agent

AutoClean is a universal, technology-independent code auditing skill for identifying cleanup opportunities without changing the repository. It is designed for Cursor, ChatGPT, and Claude workflows and is manually invoked with `/autoclean`.

## Features and benefits

- Detects languages, frameworks, package managers, databases, services, and build systems from repository evidence.
- Audits dead and unused code, duplicate logic, obsolete feature flags, unused APIs/services/dependencies, redundant database queries, and unreachable frontend components/assets.
- Builds dependency and impact context before suggesting cleanup.
- Independently validates material findings and separates evidence from interpretation.
- Assigns risk and confidence classifications so teams can prioritize safely.
- Produces structured Markdown reports with exact locations, limitations, and no-write remediation guidance.
- Operates strictly read-only: it does not edit files, execute application code, install packages, run migrations, or change external systems.

## Architecture

```text
Repository -> stack detection -> dependency/impact map -> category audits
           -> independent validation -> risk/confidence classification
           -> structured read-only report
```

The repository contains the skill instructions under `skills/autoclean/`. The PowerShell scripts manage only the current user's AutoClean installation under `.cursor/skills/autoclean`; they do not modify unrelated files.

## Prerequisites

- Windows PowerShell 5.1 or PowerShell 7+ for the management scripts.
- A compatible skill host: Cursor, ChatGPT, or Claude.
- Read access to the repository being audited.
- Internet access only when using `update.ps1` to retrieve a GitHub release.

## Installation

From a clone of this repository:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\install.ps1
```

The default destination is `$HOME\.cursor\skills\autoclean`. To replace an existing AutoClean installation deliberately:

```powershell
.\scripts\install.ps1 -Force
```

Preview without changing files:

```powershell
.\scripts\install.ps1 -WhatIf
```

## Usage examples

Start a full audit:

```text
/autoclean
```

Focus on a bounded area:

```text
/autoclean audit the checkout service, its API consumers, feature flags, and database queries
```

Re-check a finding:

```text
/autoclean independently validate AC-004 using a second evidence path
```

The skill returns a Markdown report containing scope, detected stack, dependency/impact map, findings, evidence, risk, confidence, validation status, remediation order, and limitations.

## Updating and uninstalling

Update from the latest approved GitHub release:

```powershell
.\scripts\update.ps1
```

Update a specific approved tag:

```powershell
.\scripts\update.ps1 -Version v1.0.0
```

Preview the update:

```powershell
.\scripts\update.ps1 -WhatIf
```

Uninstall only AutoClean:

```powershell
.\scripts\uninstall.ps1 -Confirm:$true
```

The update script downloads a tagged GitHub release into a temporary directory, verifies the expected skill path, and replaces only the AutoClean destination. It never overwrites unrelated files in `.cursor/skills`.

## Security and read-only restrictions

AutoClean is an analysis tool, not a refactoring tool. It must not write source, configuration, generated output, databases, tickets, comments, commits, or deployments. It must not run package installers, migrations, generators, or application code. Credentials and sensitive values must be redacted from reports. Dynamic loading, reflection, external consumers, generated code, runtime configuration, and convention-based discovery must be considered before calling anything unused.

The management scripts are intentionally separate from the audit skill. Installation, update, and uninstall change only the local skill installation and require explicit user operation.

## Sample audit report

```markdown
# AutoClean Audit Report

- Scope: `services/orders` and shared order client
- Detected stack: TypeScript, Node.js, React, PostgreSQL
- Read-only status: PASS

## Executive summary
- 2 medium-risk, high-confidence cleanup candidates
- 1 low-confidence feature-flag candidate requiring runtime confirmation

## Findings

### AC-001 — Unused exported formatter
- Category: dead-code
- Risk: Low
- Confidence: High
- Location: `services/orders/src/formatters/legacy.ts:18`
- Evidence: no imports in the workspace graph; independent repository search found no dynamic registry reference
- Likely impact: none observed; verify package boundary before removal
- Recommended next step (no changes performed): remove in a reviewed change and run the existing test suite
- Validation status: independently validated

### AC-002 — Repeated customer lookup in one request
- Category: database
- Risk: Medium
- Confidence: Medium
- Location: `services/orders/src/handlers/createOrder.ts:44,81`
- Evidence: two equivalent queries use the same request identifier; request path and query text agree
- Hidden-dependency checks: cache decorator and transaction behavior need owner confirmation
- Recommended next step (no changes performed): profile the request and consolidate only after behavior is confirmed
- Validation status: partially validated
```

## Troubleshooting

**The skill is not discovered.** Confirm that `SKILL.md` exists at `$HOME\.cursor\skills\autoclean\SKILL.md`, restart the host if it caches skills, and invoke `/autoclean` explicitly.

**Installation reports that the destination exists.** Use `-Force` only if the destination is an existing AutoClean installation. Do not point it at a shared or unrelated skill directory.

**Update cannot reach GitHub.** Check network access and the repository/tag name. The update script fails closed if the release or expected `skills/autoclean/SKILL.md` is missing.

**A finding is uncertain.** Ask AutoClean to independently validate the finding and provide the missing runtime, generated-code, configuration, or external-consumer evidence. Low confidence is an intentional safety classification.

## Contribution guidelines

Contributions should improve evidence quality, safety, portability, or report usefulness without weakening read-only behavior. Keep the skill technology-independent, avoid vendor-specific assumptions, add examples only when they clarify a decision, and update `VERSION` for releases. Test PowerShell scripts with `-WhatIf` and a temporary installation directory. Never commit credentials, API keys, private keys, customer data, or generated audit reports.
