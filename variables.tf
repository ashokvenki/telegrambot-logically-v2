variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type = string
}

variable "dynamo_table" {
  type = string
}

variable "s3_bucket" {
  type = string
}

variable "lambda_function_name" {
  type = string
}

variable "telegram_token" {
  type      = string
  sensitive = true
}
