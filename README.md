# aws_lambda_rest

Minimal AWS Lambda function deployed as a Docker container via GitHub Actions.

## What it does

Exposes a single POST endpoint. When it receives a JSON payload with a `message` field, it:
1. Generates a random 32-character hex string
2. POSTs that string to an external URL (`CALLBACK_URL`)
3. Returns the same random string in the response

## Structure

```
aws_lambda_rest/
├── .github/workflows/
│   └── deploy_aws_lambda.yaml   # CI/CD: build image → push to ECR → deploy Lambda
├── src/lambda_rest/
│   └── lambda_function.py       # Lambda handler (single file, no framework)
├── Dockerfile                   # Multi-stage build using uv + Lambda base image
├── pyproject.toml               # Single dependency: requests
├── uv.lock                      # Locked dependencies
└── .env.example                 # Required environment variables
```

## Request format

```
POST /
Content-Type: application/json

{"message": "hello"}
```

Response:
```json
{"response": "a3f2..."}
```

The same payload is also forwarded via POST to `CALLBACK_URL`.

## Environment variables

| Variable       | Description                              |
|----------------|------------------------------------------|
| `CALLBACK_URL` | External REST endpoint to forward result |

## Deployment

Set the following GitHub secrets before pushing to `main`:

| Secret                    | Description                    |
|---------------------------|--------------------------------|
| `AWS_ACCESS_KEY_ID`       | AWS IAM access key             |
| `AWS_SECRET_ACCESS_KEY`   | AWS IAM secret key             |
| `AWS_LAMBDA_EXECUTION_ROLE` | ARN of the Lambda execution role |
| `CALLBACK_URL`            | External endpoint URL          |

On every push to `main`, the workflow builds the Docker image, pushes it to ECR (`lambda_rest` repository), and deploys it to a Lambda function named `lambda-rest`.
