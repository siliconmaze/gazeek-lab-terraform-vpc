variable "region" {
  description = "AWS Region."
  type        = string
  default     = "eu-west-2"
}

variable "name" {
  description = "The start of both role names."
  type        = string
  default     = "terraform-vpc"
}

variable "state_bucket" {
  description = "A name for the new state bucket. It must be unique across all of S3."
  type        = string
}

variable "github_subject_prefix" {
  description = "How GitHub names your repo when it signs in. Get it with: gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix"
  type        = string

  validation {
    condition     = can(regex("^repo:[^/:*?]+/[^/:*?]+$", var.github_subject_prefix))
    error_message = "It looks like repo:OWNER/REPO, or repo:OWNER@ID/REPO@ID for a newer repo."
  }
}

variable "create_oidc_provider" {
  description = "An AWS account can have GitHub's provider only once. Set false if yours already has it."
  type        = bool
  default     = true
}
