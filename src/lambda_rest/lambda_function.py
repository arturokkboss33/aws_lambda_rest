import json
import os
import secrets

import requests


CALLBACK_URL = os.environ["CALLBACK_URL"]


def lambda_handler(event: dict, context: object) -> dict:
    try:
        body = json.loads(event.get("body") or "{}")
        incoming = body.get("message", "")

        if not incoming:
            return {"statusCode": 400, "body": json.dumps({"error": "Missing 'message' field"})}

        random_string = secrets.token_hex(16)

        requests.post(CALLBACK_URL, json={"response": random_string}, timeout=10)

        return {"statusCode": 200, "body": json.dumps({"response": random_string})}

    except Exception as e:
        return {"statusCode": 500, "body": json.dumps({"error": str(e)})}
