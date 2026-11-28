resource "aws_cloudwatch_log_group" "app" {
  name              = "/day13/app"
  retention_in_days = 1
}

resource "aws_sns_topic" "alerts" {
  name = "day13-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_metric_alarm" "app_down" {
  alarm_name          = "day13-app-down"
  namespace           = "Day13"
  metric_name         = "AppUp"
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
