output "github_settings" {
  description = "What to add in the GitHub repo's settings."
  value = {
    secret_STATE_BUCKET       = aws_s3_bucket.state.bucket
    secret_AWS_PLAN_ROLE_ARN  = aws_iam_role.github["plan"].arn
    secret_AWS_APPLY_ROLE_ARN = aws_iam_role.github["apply"].arn
    variable_AWS_REGION       = var.region
  }
}
