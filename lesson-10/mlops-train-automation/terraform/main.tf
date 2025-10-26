terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}


provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}
  

# IAM role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "lambda-basic-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

  
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}


# Lambda Validate
resource "aws_lambda_function" "validate_lambda" {
  function_name = "validate-data"
  role          = aws_iam_role.lambda_role.arn
  handler       = "validate.handler"
  runtime       = "python3.10"
  filename      = "${path.module}/lambda/validate.zip"
}
  

# Lambda LogMetrics
resource "aws_lambda_function" "log_lambda" {
  function_name = "log-metrics"
  role          = aws_iam_role.lambda_role.arn
  handler       = "log_metrics.handler"
  runtime       = "python3.10"
  filename      = "${path.module}/lambda/log_metrics.zip"
}

# IAM role for Step Function
resource "aws_iam_role" "stepfn_role" {
  name = "stepfunction-exec-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "states.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}  

resource "aws_iam_role_policy" "stepfn_policy" {
  role = aws_iam_role.stepfn_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = ["lambda:InvokeFunction"],
      Resource = [
        aws_lambda_function.validate_lambda.arn,
        aws_lambda_function.log_lambda.arn
      ]
    }]
  })
}  

# Step Function State Machine
resource "aws_sfn_state_machine" "train_pipeline" {
  name = "train-model-pipeline"
  role_arn = aws_iam_role.stepfn_role.arn


  definition = jsonencode({
    Comment = "Model training pipeline",
    StartAt = "ValidateData",
    States = {
      ValidateData = {
        Type = "Task",
        Resource = aws_lambda_function.validate_lambda.arn,
        Next = "LogMetrics"
      },
      LogMetrics = {
        Type = "Task",
        Resource = aws_lambda_function.log_lambda.arn,
        End = true
      }
    }
  })
}  