data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Default VPC + default security group: outbound allowed, nothing inbound from the internet
resource "aws_instance" "app" {
  ami                  = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type        = "t3.small"
  iam_instance_profile = aws_iam_instance_profile.ec2.name
  tags                 = { Name = "day13-app" }

  # First boot: Docker for the app, cron for the health check.
  # Every minute: AppUp = 1 if /health answers, else 0 -> CloudWatch metric.
  user_data = <<-EOT
    #!/bin/bash
    dnf install -y docker cronie
    systemctl enable --now docker crond
    echo '* * * * * root curl -fs -m 5 localhost:8000/health && v=1 || v=0; aws cloudwatch put-metric-data --region us-east-1 --namespace Day13 --metric-name AppUp --value $v' > /etc/cron.d/day13-health
  EOT
}
