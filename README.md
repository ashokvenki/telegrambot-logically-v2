# Logically -- Serverless Telegram Bot (AWS + Terraform)

## Overview

Logically is a fully serverless Telegram chatbot built using AWS Lambda
and deployed with Terraform.\
Users interact with the bot through Telegram, which sends messages to an
API Gateway webhook. The webhook triggers a Lambda function that
processes messages, stores data, and replies in real time.

The goal of the project is to demonstrate real-world cloud architecture,
Infrastructure‑as‑Code, least‑privilege security, persistence, and
production observability.

------------------------------------------------------------------------

## Architecture

**Flow of a message** 1. User sends a message in Telegram 2. Telegram
sends an HTTPS request to API Gateway (webhook) 3. API Gateway invokes
AWS Lambda 4. Lambda processes the message 5. Lambda reads/writes data
to DynamoDB and S3 6. Lambda sends a response back to Telegram

**AWS Services Used** - API Gateway → public HTTPS endpoint - Lambda →
bot logic and responses - DynamoDB → persistent user notes/messages - S3
→ file storage - IAM → security permissions - CloudWatch → logs,
monitoring, and alarms

------------------------------------------------------------------------

## Terraform Structure (Refactor)

The infrastructure is modularized:

modules/ - api_gateway → webhook endpoint - lambda → bot execution and
logging - dynamodb → persistent database - s3 → file storage - iam →
least‑privilege permissions

### Why modules?

Before: all resources in one file (hard to maintain)\
After: reusable, readable, and production‑style infrastructure.

------------------------------------------------------------------------

## Security (IAM Hardening)

We replaced broad permissions with **least privilege**.

Lambda is only allowed: - DynamoDB: GetItem, PutItem, Scan (only on the
bot table) - S3: GetObject, PutObject (only on the bot bucket) -
CloudWatch: write logs

This prevents unauthorized access to other AWS resources.

------------------------------------------------------------------------

## Data Persistence

### DynamoDB

Stores user data: - user_id - note_id - note text

This proves the bot remembers users between messages.

### S3

Used to store uploaded files and retrieve them later.

------------------------------------------------------------------------

## Deployment

### Prerequisites

-   AWS Lab credentials
-   Terraform installed
-   AWS CLI configured

### Deploy

``` bash
terraform init
terraform plan
terraform apply
```

### Destroy

``` bash
terraform destroy
```

------------------------------------------------------------------------

## Webhook Setup

After deployment, set Telegram webhook:

``` bash
curl "https://api.telegram.org/bot<TOKEN>/setWebhook?url=<API_GATEWAY_URL>/webhook"
```

Telegram will now send messages directly to AWS.

------------------------------------------------------------------------

## Observability (CloudWatch Monitoring)

Production systems must be monitored. We implemented full observability.

### Structured Logging

Every request logs a JSON entry:

Fields: - level (INFO/ERROR) - timestamp - request_id - user_id -
command - outcome (success/failure) - error message - stack trace on
failure

This allows debugging real users.

### Log Management

Terraform creates:

    /aws/lambda/telegram-bot

Retention:

    14 days

Logs are automatically deleted afterward (best practice).

### Error Detection

A CloudWatch **metric filter** scans logs: Pattern:

    ERROR

### Alarm

CloudWatch Alarm triggers when:

    ≥ 1 error within 5 minutes

This simulates real production monitoring where developers are alerted
if the system fails.

------------------------------------------------------------------------

## How to View Logs

CLI:

``` bash
aws logs tail /aws/lambda/telegram-bot --follow --region us-east-1
```

AWS Console: CloudWatch → Log Groups → /aws/lambda/telegram-bot

------------------------------------------------------------------------

## Why This Matters

This project demonstrates: - Serverless application design -
Infrastructure as Code - Secure IAM practices - Persistent storage -
Monitoring and alerting - Real production debugging workflow

It is essentially a small‑scale production cloud application.

------------------------------------------------------------------------

## Troubleshooting

Bot not replying: 1. Check webhook 2. Check Lambda logs 3. Look for
ERROR entries 4. Verify API Gateway URL

Webhook check:

``` bash
curl https://api.telegram.org/bot<TOKEN>/getWebhookInfo
```

------------------------------------------------------------------------

## Conclusion

CloudBots is not just a chatbot --- it is a complete cloud system
showing how real applications are deployed, secured, monitored, and
maintained in AWS using modern DevOps practices.
