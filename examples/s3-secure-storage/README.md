# S3 secure storage: module and policy as a pair

A worked example of the pattern this hackathon teaches: author a Terraform module and a matching Terraform Policy together, and test both without cloud credentials.

## What the module does

Creates an S3 bucket that is secure by default:

| Control | Setting | Caller can change it? |
| --- | --- | --- |
| Versioning | `Enabled` | No |
| Encryption | `aws:kms` when `kms_key_arn` is set, otherwise `AES256` | Choose KMS or S3-managed only |
| Public access block | All four flags `true` | No |
| Object ownership | `BucketOwnerEnforced` (ACLs disabled) | No |
| Transport | Bucket policy denies requests where `aws:SecureTransport` is `false` | No |

Inputs: `bucket_name` (validated), `kms_key_arn` (default `null`), `force_destroy` (default `false`), `tags`.
Outputs: `bucket_id`, `bucket_arn`.

The TLS policy uses `jsonencode`, not the `aws_iam_policy_document` data source, because mock providers return random strings for data sources and the policy content would not be testable.

## Layout

```text
.
├── versions.tf
├── variables.tf
├── main.tf
├── outputs.tf
├── tests/
│   └── s3_secure_storage.tftest.hcl       # terraform test, mock AWS provider
└── policy/
    ├── policies/s3-secure-storage.policy.hcl
    └── tests/s3-secure-storage.policytest.hcl
```

## Run the tests

You need Terraform 1.14 or later and tfpolicy 0.5.0. No AWS credentials are needed.

Module tests (mock provider, `command = plan`):

```bash
terraform init -backend=false
terraform test
```

Policy checks and tests:

```bash
tfpolicy validate --policies=policy/policies
tfpolicy test --policies=policy/policies --tests=policy/tests
```

## What the tests cover

Module: secure defaults (versioning, AES256, all four public access block flags, ownership, TLS deny), the KMS path, KMS not weakening other controls, and invalid bucket names rejected by validation.

Policy: for each of the three rules there is at least one pass and one fail case, plus null and omitted attribute cases. `tfpolicy test` evaluates only the `condition`, not `error_message`, so read the messages yourself.

## How the module and policy relate

```mermaid
flowchart LR
    A[Engineer with Copilot] -->|uses| M[Secure module]
    A -->|writes raw resources| R[Ad hoc S3 config]
    M --> P{Terraform Policy}
    R --> P
    P -->|compliant| OK[Plan proceeds]
    P -->|violates a rule| X[Mandatory: run blocked]
```

- The module makes the compliant path the easy path. Nobody has to remember the settings.
- The policy makes it mandatory. It applies to any S3 configuration in a run, including code that never used the module.
- Both are tested offline, so Copilot output can be checked on a laptop before it reaches a workspace.

## Limits (assumptions to be aware of)

- The policy rules check each companion resource that exists. A bucket with no public access block resource at all is not flagged. Presence enforcement needs a bucket-anchored rule using `core::getresources()`.
- The policy checks encryption algorithm only. It does not require a customer-managed KMS key.
- The `tfpolicy` rules assume AWS provider 6.x, matching `required_providers` in the policy file.
