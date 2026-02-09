# Logically — Serverless Telegram Bot (AWS + Terraform)

## Project Overview
Logically is a fully serverless Telegram chatbot deployed on AWS using Infrastructure‑as‑Code (Terraform).
The bot allows users to store notes, upload files/photos, ask simple questions, and retrieve live weather information from an external web API.

Key cloud concepts demonstrated:
- Event‑driven architecture
- Persistent NoSQL storage
- Object storage
- Monitoring & alerting
- External HTTP API integration
- Automated deployment and teardown

No EC2 or servers are used — the backend runs only when a user sends a Telegram message.

---

## Architecture (High Level)
User → Telegram → API Gateway (Webhook) → AWS Lambda → AWS Services

| AWS Service | Role |
|---|---|
API Gateway | Public HTTPS endpoint receiving Telegram webhook |
Lambda | Bot logic and command handling |
DynamoDB | Stores user notes |
S3 | Stores uploaded files/photos |
CloudWatch | Logging, monitoring, alarms |
Terraform | Infrastructure provisioning |

Flow:
1. User sends a Telegram message
2. Telegram calls API Gateway webhook
3. API Gateway invokes Lambda
4. Lambda processes the command
5. Lambda reads/writes DynamoDB or S3 or calls external API
6. Lambda sends response back to Telegram

---

## Bot Features & Commands
• hello / hi / hey — greeting  
• help — show commands  
• save <note> — save a personal note  
• list — retrieve saved notes  
• Upload photo/file — stored in S3  
• solve 10+5 — simple math solving  
• help me solve <equation> — guided solving  
• weather <city> — live weather info (external API)  
• crash — intentionally triggers monitoring alarm

---

## Data Storage

### DynamoDB
Table: `telegram-user-notes`

Keys:
- user_id (Partition Key)
- note_id (Sort Key)

Each user only sees their own notes.

### S3
Bucket: `telegram-user-files-dev`

Files stored using:
user_id/filename

Prevents filename conflicts and organizes uploads per user.

---

## Deployment

### Prerequisites
• AWS Academy Learner Lab running  
• AWS CLI configured (session credentials)  
• Terraform installed

### Deploy
```
terraform init
terraform apply
```

Then set Telegram webhook:
```
https://api.telegram.org/bot<TOKEN>/setWebhook?url=<API_GATEWAY_URL>/webhook
```

### Destroy
```
terraform destroy
```
Removes Lambda, API Gateway, DynamoDB, S3, CloudWatch.

---

## Monitoring & Observability

### Structured Logging
Every request logs:
- timestamp
- request_id
- user_id
- command
- outcome (success/failure)
- error message (if any)

Log Group:
/aws/lambda/telegram-bot

Retention: 14 days

### Alerting
CloudWatch Metric Filter:
Pattern → "ERROR"

Alarm triggers when:
≥ 1 error within 5 minutes

This simulates real production monitoring.

---

## External API Integration

### API's Used
1.Open‑Meteo Weather API
https://open-meteo.com/
2.Official Joke API
https://official-joke-api.appspot.com/
2.Dog CEO Random Dog API
https://dog.ceo/dog-api/

### Purpose
1.Provide real‑time weather data for a requested city.
2.Provide dynamic text content so the bot can return a random joke to the user.
3.Demonstrate media handling by sending an image retrieved from an external service.

### Endpoints Used
1. Geocoding (City → Coordinates)
https://geocoding-api.open-meteo.com/v1/search?name=<city>
   Current Weather
https://api.open-meteo.com/v1/forecast?latitude=<lat>&longitude=<lon>&current_weather=true

2.Random Joke:
https://official-joke-api.appspot.com/random_joke

3.Random Dog Image:
https://dog.ceo/api/breeds/image/random

### HTTP Method
GET request from AWS Lambda

### Authentication
No authentication required (public API).  
Telegram token stored securely in Lambda environment variables (not hardcoded).

### Runtime Behavior
1. User types: weather berlin
2. Lambda queries geocoding API
3. Retrieves coordinates
4. Lambda queries weather API
5. Parses JSON response
6. Sends formatted weather to user

### Failure Handling
Implemented protections:
• 5‑second request timeout  
• try/except error handling  
• user‑friendly fallback message  
• error logged to CloudWatch  
• alarm triggered on failures

If API unavailable:
“I couldn't reach the weather service right now. Please try again later.”


### Why Multiple APIs Matter
The bot integrates three different types of external services:
• Structured data API (Weather)
• Text content API (Joke)
• Media API (Dog Image)

This demonstrates the Lambda function can:
• perform outbound HTTP requests
• parse JSON responses
• handle failures
• and return both text and media to users.

---

## Security
• Secrets stored in environment variables  
• No hardcoded tokens  
• Least‑privilege IAM policies  
• Tagged resources (Project, Owner, Environment)

---

## Operability
The system supports:
• reproducible deployments
• auto scaling (Lambda)
• centralized logs
• automated monitoring
• full cleanup via terraform destroy

---

## Limitations
• Basic conversational intelligence (rule‑based only)
• No authentication beyond Telegram user ID
• Weather feature depends on external API availability
• DynamoDB scan used (not optimized query)
• No long‑term conversation memory

---

## Future Improvements
• Add AI/NLP chatbot responses
• User preferences (units, favorite cities)
• Scheduled notifications
• Web dashboard interface
• Replace DynamoDB scan with indexed queries
• Multiple external APIs (news, quotes, translation)
• Caching API responses to reduce latency
