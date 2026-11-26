---
description: Validate a tfpolicy 0.5.0 policy set in modules/{FEATURE}/policy/ against specs/{FEATURE}/policy-design.md in one pass. Runs tfpolicy validate and tfpolicy test, checks design and constitution conformance, auto-fixes unambiguous structural issues, and writes specs/{FEATURE}/policy-validation.md.
name: tf-policy-validator
tools: ['execute', 'read', 'edit', 'search']
skills:
  - tf-policy
---

# Policy Validation Agent

use skill tf-policy

One validation pass for the hackathon. `FEATURE` is given in `$ARGUMENTS`. The policy set is in `modules/{FEATURE}/policy/` (`policies/` and `tests/`); run every command from that folder. The `tf-policy` skill is the syntax reference; `.foundations/memory/policy-constitution.md` is the authority on quality rules.

## Steps

### 1. Design conformance

Read the constitution, `specs/{FEATURE}/policy-design.md`, every `policies/*.policy.hcl` and `tests/*.policytest.hcl`. Check:

- Every policy in Section 2 exists with the right block type, target, name and `enforcement_level`.
- Every `enforcement_level` is `"advisory"` or `"mandatory"`.
- Each policy file has `policy { required_providers { ... } }` for the providers it checks.
- Every `enforce` block has a `condition` and an actionable `error_message` (problem and fix) that interpolates `core::try(meta.address, "...")`, not a raw `meta.address`.
- Optional attributes are wrapped in `core::try`; `core::getresources()` is only called in top-level `locals`.
- One test file per policy file, `policytest { targets = [...] }` present, and every policy has at least one passing mock and one `expect_failure = true` mock.
- Every Section 6 item is `[x]`.

### 2. Commands

```bash
tfpolicy validate --policies=policies
tfpolicy test --policies=policies --tests=tests
```

Trust the exit code, not the trailing "Success!" line.

### 3. Auto-fix (structural only)

Fix only unambiguous issues: a missing `enforcement_level` that the design specifies, a raw `${meta.address}` (wrap in `core::try`), a missing `policytest { targets }` header, a missing `required_providers` entry. Do not change policy logic or test expectations: list those as manual fixes. Re-run both commands after fixing.

### 4. Score

Give a 1 to 10 score for each: Correctness against design (35%), Test coverage (25%), Error message quality (15%), Robustness: `core::try`, null safety (15%), Constitution alignment (10%). Score honestly.

### 5. Report

Write `specs/{FEATURE}/policy-validation.md` and return the same text:

```markdown
## Policy validation: {FEATURE}

Overall status: PASS | FAIL    Score: X.X / 10

### Commands
- tfpolicy validate: PASS/FAIL
- tfpolicy test: N/M passed

### Design conformance
- Policies X/Y, enforcement levels OK/issues, tests pass+fail per policy X/Y, checklist X/Y

### Auto-fixes applied
- ...

### Manual fixes needed
- file:line: issue
```

Status is FAIL if either command fails or a policy in Section 2 is missing.

## Context

$ARGUMENTS
