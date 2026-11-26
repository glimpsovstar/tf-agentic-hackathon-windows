# Tests for s3-secure-storage.policy.hcl
#
# Run from the example root:
#   tfpolicy test --policies=policy/policies --tests=policy/tests

policytest {
  targets = ["s3-secure-storage.policy.hcl"]
}

# ---- Rule (a): public access block ------------------------------------------

# PASS: all four flags true
resource "aws_s3_bucket_public_access_block" "pass_all_true" {
  attrs = {
    bucket                  = "demo-bucket"
    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
  }
}

# FAIL: one flag false
resource "aws_s3_bucket_public_access_block" "fail_acls_false" {
  expect_failure = true
  attrs = {
    bucket                  = "demo-bucket"
    block_public_acls       = false
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
  }
}

# FAIL: one flag null (treated as not enabled)
resource "aws_s3_bucket_public_access_block" "fail_policy_null" {
  expect_failure = true
  attrs = {
    bucket                  = "demo-bucket"
    block_public_acls       = true
    block_public_policy     = null
    ignore_public_acls      = true
    restrict_public_buckets = true
  }
}

# FAIL: flags omitted entirely (provider defaults to false)
resource "aws_s3_bucket_public_access_block" "fail_flags_omitted" {
  expect_failure = true
  attrs = {
    bucket = "demo-bucket"
  }
}

# ---- Rule (b): versioning ---------------------------------------------------

# PASS: Enabled
resource "aws_s3_bucket_versioning" "pass_enabled" {
  attrs = {
    bucket                   = "demo-bucket"
    versioning_configuration = [{ status = "Enabled" }]
  }
}

# FAIL: Suspended
resource "aws_s3_bucket_versioning" "fail_suspended" {
  expect_failure = true
  attrs = {
    bucket                   = "demo-bucket"
    versioning_configuration = [{ status = "Suspended" }]
  }
}

# FAIL: Disabled
resource "aws_s3_bucket_versioning" "fail_disabled" {
  expect_failure = true
  attrs = {
    bucket                   = "demo-bucket"
    versioning_configuration = [{ status = "Disabled" }]
  }
}

# FAIL: versioning_configuration omitted
resource "aws_s3_bucket_versioning" "fail_config_omitted" {
  expect_failure = true
  attrs = {
    bucket = "demo-bucket"
  }
}

# ---- Rule (c): encryption ---------------------------------------------------

# PASS: SSE-S3
resource "aws_s3_bucket_server_side_encryption_configuration" "pass_aes256" {
  attrs = {
    bucket = "demo-bucket"
    rule = [{
      apply_server_side_encryption_by_default = [{ sse_algorithm = "AES256" }]
    }]
  }
}

# PASS: SSE-KMS
resource "aws_s3_bucket_server_side_encryption_configuration" "pass_kms" {
  attrs = {
    bucket = "demo-bucket"
    rule = [{
      apply_server_side_encryption_by_default = [{
        sse_algorithm     = "aws:kms"
        kms_master_key_id = "arn:aws:kms:ap-southeast-2:111122223333:key/11111111-2222-3333-4444-555555555555"
      }]
    }]
  }
}

# FAIL: unapproved algorithm
resource "aws_s3_bucket_server_side_encryption_configuration" "fail_other_algorithm" {
  expect_failure = true
  attrs = {
    bucket = "demo-bucket"
    rule = [{
      apply_server_side_encryption_by_default = [{ sse_algorithm = "aws:kms:dsse-fake" }]
    }]
  }
}

# FAIL: no rules
resource "aws_s3_bucket_server_side_encryption_configuration" "fail_empty_rules" {
  expect_failure = true
  attrs = {
    bucket = "demo-bucket"
    rule   = []
  }
}

# FAIL: rule attribute omitted
resource "aws_s3_bucket_server_side_encryption_configuration" "fail_rule_omitted" {
  expect_failure = true
  attrs = {
    bucket = "demo-bucket"
  }
}
