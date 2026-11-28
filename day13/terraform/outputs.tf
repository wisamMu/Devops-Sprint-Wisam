output "instance_id" {
  value = aws_instance.app.id
}

output "gha_role_arn" {
  value     = aws_iam_role.gha.arn
  sensitive = true
}
