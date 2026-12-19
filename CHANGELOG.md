# Change Log

All notable changes to this project will be documented in this file.

This project uses Semantic Versioning: `MAJOR.MINOR.PATCH`.

## [Unreleased]

### Added

- Local AWS credential and profile setup guidance.
- Shared S3 backend setup guidance for multiple machines.
- Documentation for `terraform init -reconfigure` and `terraform state list`.
- Argument validation and a usage message for `scripts/check-plan.sh`.

## [0.1.0] - 2026-12-19

### Added

- Initial documented and workflow-backed Terraform VPC configuration.
- GitHub Actions workflows for plan, apply, rebuild and drift detection.
- S3 remote state, state locking and GitHub OIDC bootstrap roles.
- Destructive-change protection using the `allow-destroy` pull-request label.
