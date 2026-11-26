# S3 secure storage policy
#
# Pairs with the module in the parent folder. The module makes the compliant
# path the easy path; this policy makes it mandatory for any S3 bucket
# configuration, whether or not it came from the module.
#
# Rules:
# - aws_s3_bucket_public_access_block: all four flags must be true
# - aws_s3_bucket_versioning: status must be "Enabled"
# - aws_s3_bucket_server_side_encryption_configuration: every rule must use
#   aws:kms or AES256
#
# NOTE: these rules check each companion resource that exists. They do not
# fail a bucket that has no companion resource at all. Add a parent-anchored
# rule with core::getresources() if you need presence enforcement.

policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}

resource_policy "aws_s3_bucket_public_access_block" "all_flags_true" {
  enforcement_level = "mandatory"

  locals {
    # core::try covers a missing attribute; the explicit null check covers
    # an attribute that is present but null.
    block_public_acls_raw       = core::try(attrs.block_public_acls, null)
    block_public_policy_raw     = core::try(attrs.block_public_policy, null)
    ignore_public_acls_raw      = core::try(attrs.ignore_public_acls, null)
    restrict_public_buckets_raw = core::try(attrs.restrict_public_buckets, null)

    block_public_acls       = local.block_public_acls_raw == null ? false : local.block_public_acls_raw
    block_public_policy     = local.block_public_policy_raw == null ? false : local.block_public_policy_raw
    ignore_public_acls      = local.ignore_public_acls_raw == null ? false : local.ignore_public_acls_raw
    restrict_public_buckets = local.restrict_public_buckets_raw == null ? false : local.restrict_public_buckets_raw
  }

  enforce {
    condition     = local.block_public_acls && local.block_public_policy && local.ignore_public_acls && local.restrict_public_buckets
    error_message = "S3 public access block must set block_public_acls, block_public_policy, ignore_public_acls and restrict_public_buckets to true."
  }
}

resource_policy "aws_s3_bucket_versioning" "versioning_enabled" {
  enforcement_level = "mandatory"

  locals {
    config_raw = core::try(attrs.versioning_configuration, null)
    config     = local.config_raw != null ? local.config_raw : []
    enabled    = [for c in local.config : c if core::try(c.status, null) == "Enabled"]
  }

  enforce {
    condition     = core::length(local.config) > 0 && core::length(local.enabled) == core::length(local.config)
    error_message = "S3 bucket versioning must be configured with status 'Enabled' (not 'Suspended' or 'Disabled')."
  }
}

resource_policy "aws_s3_bucket_server_side_encryption_configuration" "approved_algorithm" {
  enforcement_level = "mandatory"

  locals {
    rules_raw = core::try(attrs.rule, null)
    rules     = local.rules_raw != null ? local.rules_raw : []
    # One entry per rule: the algorithm, or "" when it is missing or null.
    algorithms = [
      for r in local.rules :
      core::try(r.apply_server_side_encryption_by_default[0].sse_algorithm, null) != null ? r.apply_server_side_encryption_by_default[0].sse_algorithm : ""
    ]
    approved = [for a in local.algorithms : a if a == "aws:kms" || a == "AES256"]
  }

  enforce {
    condition     = core::length(local.rules) > 0 && core::length(local.approved) == core::length(local.algorithms)
    error_message = "S3 bucket encryption must use sse_algorithm 'aws:kms' or 'AES256' in every rule."
  }
}
