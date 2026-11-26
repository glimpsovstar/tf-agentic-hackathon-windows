variable "bucket_name" {
  description = "Globally unique S3 bucket name (3 to 63 characters: lowercase letters, numbers, dots and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3 to 63 characters, lowercase letters, numbers, dots or hyphens, and start and end with a letter or number."
  }
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for SSE-KMS. When null, the bucket uses SSE-S3 (AES256)."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow the bucket to be destroyed even when it contains objects."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to the bucket."
  type        = map(string)
  default     = {}
}
