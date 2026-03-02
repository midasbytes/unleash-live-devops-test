#!/usr/bin/env python3
"""
End-to-end test script for the Unleash Live AWS DevOps Assessment.

Authenticates via Cognito, then calls /greet and /dispatch endpoints
in both us-east-1 and eu-west-1 concurrently, with assertions and
latency measurement.

Required environment variables:
  COGNITO_USER_POOL_ID  - Cognito User Pool ID
  COGNITO_CLIENT_ID     - Cognito App Client ID
  US_EAST_1_API_URL     - API Gateway endpoint in us-east-1
  EU_WEST_1_API_URL     - API Gateway endpoint in eu-west-1
  TEST_USERNAME         - Cognito test user email
  TEST_PASSWORD         - Cognito test user password
"""

import json
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

import boto3
import requests


def get_env(name):
    value = os.environ.get(name)
    if not value:
        print(f"ERROR: Environment variable {name} is required")
        sys.exit(1)
    return value


def authenticate(user_pool_id, client_id, username, password):
    """Authenticate with Cognito and return an ID token."""
    region = user_pool_id.split("_")[0]
    client = boto3.client("cognito-idp", region_name=region)

    response = client.initiate_auth(
        ClientId=client_id,
        AuthFlow="USER_PASSWORD_AUTH",
        AuthParameters={
            "USERNAME": username,
            "PASSWORD": password,
        },
    )

    id_token = response["AuthenticationResult"]["IdToken"]
    print(f"[AUTH] Successfully authenticated as {username}")
    return id_token


def call_endpoint(api_url, path, token, region_label):
    """Call an API endpoint and return the result with timing info."""
    url = f"{api_url}{path}"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    start = time.time()
    try:
        response = requests.post(url, headers=headers, timeout=30)
        elapsed_ms = (time.time() - start) * 1000

        result = {
            "region": region_label,
            "path": path,
            "status_code": response.status_code,
            "elapsed_ms": round(elapsed_ms, 1),
            "body": None,
        }

        if response.status_code == 200:
            result["body"] = response.json()
        else:
            result["body"] = response.text

        return result
    except Exception as e:
        elapsed_ms = (time.time() - start) * 1000
        return {
            "region": region_label,
            "path": path,
            "status_code": 0,
            "elapsed_ms": round(elapsed_ms, 1),
            "body": str(e),
        }


def run_tests():
    # Load configuration
    user_pool_id = get_env("COGNITO_USER_POOL_ID")
    client_id = get_env("COGNITO_CLIENT_ID")
    us_east_1_url = get_env("US_EAST_1_API_URL")
    eu_west_1_url = get_env("EU_WEST_1_API_URL")
    username = get_env("TEST_USERNAME")
    password = get_env("TEST_PASSWORD")

    print("=" * 60)
    print("Unleash Live AWS DevOps Assessment - API Tests")
    print("=" * 60)

    # Authenticate
    print("\n--- Authentication ---")
    token = authenticate(user_pool_id, client_id, username, password)

    # Define all test calls
    test_calls = [
        (us_east_1_url, "/greet", token, "us-east-1"),
        (eu_west_1_url, "/greet", token, "eu-west-1"),
        (us_east_1_url, "/dispatch", token, "us-east-1"),
        (eu_west_1_url, "/dispatch", token, "eu-west-1"),
    ]

    # Execute concurrently
    print("\n--- Executing API Calls (concurrent) ---")
    results = []
    with ThreadPoolExecutor(max_workers=4) as executor:
        futures = {
            executor.submit(call_endpoint, url, path, tok, region): (region, path)
            for url, path, tok, region in test_calls
        }
        for future in as_completed(futures):
            result = future.result()
            results.append(result)

    # Sort results for consistent output
    results.sort(key=lambda r: (r["region"], r["path"]))

    # Display results
    print("\n--- Results ---")
    all_passed = True
    for r in results:
        status = "PASS" if r["status_code"] == 200 else "FAIL"
        if status == "FAIL":
            all_passed = False

        print(f"\n[{status}] {r['region']} {r['path']}")
        print(f"  Status: {r['status_code']}")
        print(f"  Latency: {r['elapsed_ms']} ms")
        if r["body"]:
            if isinstance(r["body"], dict):
                print(f"  Response: {json.dumps(r['body'], indent=2)}")
            else:
                print(f"  Response: {r['body'][:200]}")

    # Summary
    print("\n" + "=" * 60)
    print("Summary")
    print("=" * 60)
    passed = sum(1 for r in results if r["status_code"] == 200)
    total = len(results)
    print(f"  Passed: {passed}/{total}")

    # Latency summary
    greet_results = [r for r in results if r["path"] == "/greet" and r["status_code"] == 200]
    dispatch_results = [r for r in results if r["path"] == "/dispatch" and r["status_code"] == 200]

    if greet_results:
        latencies = ", ".join(f"{r['region']}={r['elapsed_ms']}ms" for r in greet_results)
        print(f"  /greet latencies: {latencies}")
    if dispatch_results:
        latencies = ", ".join(f"{r['region']}={r['elapsed_ms']}ms" for r in dispatch_results)
        print(f"  /dispatch latencies: {latencies}")

    # Assertions
    print("\n--- Assertions ---")

    # Check all returned 200
    for r in results:
        if r["status_code"] != 200:
            print(f"  FAIL: {r['region']} {r['path']} returned {r['status_code']}")

    # Check /greet responses contain expected fields
    for r in greet_results:
        body = r["body"]
        assert "message" in body, f"Missing 'message' in {r['region']} /greet response"
        assert "requestId" in body, f"Missing 'requestId' in {r['region']} /greet response"
        assert "region" in body, f"Missing 'region' in {r['region']} /greet response"
        expected_region = r["region"]
        assert body["region"] == expected_region, (
            f"Region mismatch in /greet: expected {expected_region}, got {body['region']}"
        )
        print(f"  PASS: {r['region']} /greet response fields valid")

    # Check /dispatch responses contain expected fields
    for r in dispatch_results:
        body = r["body"]
        assert "taskArns" in body, f"Missing 'taskArns' in {r['region']} /dispatch response"
        assert "region" in body, f"Missing 'region' in {r['region']} /dispatch response"
        print(f"  PASS: {r['region']} /dispatch response fields valid")

    if all_passed:
        print("\nAll tests PASSED!")
    else:
        print("\nSome tests FAILED!")
        sys.exit(1)


if __name__ == "__main__":
    run_tests()

    