resource "aws_cloudwatch_log_metric_filter" "error_filter" {
  name           = "telegram-bot-error-filter"
  log_group_name = aws_cloudwatch_log_group.lambda_logs.name
  pattern = "{ $.level = \"ERROR\" }"

  metric_transformation {
    name      = "TelegramBotErrors"
    namespace = "TelegramBot"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "error_alarm" {
  alarm_name          = "telegram-bot-error-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "TelegramBotErrors"
  namespace           = "TelegramBot"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Triggers when Lambda logs an error"
  treat_missing_data  = "notBreaching"
}
