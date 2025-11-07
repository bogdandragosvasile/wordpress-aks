#!/bin/bash
set -euo pipefail

ENVIRONMENT=${1:-staging}
BASE_URL=""

case "${ENVIRONMENT}" in
  staging)
    BASE_URL=${STAGING_URL:-"https://staging.wordpress.example.com"}
    ;;
  production)
    BASE_URL=${PRODUCTION_URL:-"https://wordpress.example.com"}
    ;;
  *)
    echo "Unknown environment: ${ENVIRONMENT}"
    exit 1
    ;;
esac

echo "Running smoke tests for ${ENVIRONMENT}..."
echo "Base URL: ${BASE_URL}"

# Test homepage
echo "Testing homepage..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}")
if [ "${HTTP_CODE}" != "200" ]; then
  echo "ERROR: Homepage returned HTTP ${HTTP_CODE}"
  exit 1
fi

# Test WordPress admin
echo "Testing WordPress admin..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/wp-admin")
if [ "${HTTP_CODE}" != "200" ] && [ "${HTTP_CODE}" != "302" ]; then
  echo "ERROR: Admin page returned HTTP ${HTTP_CODE}"
  exit 1
fi

# Test health endpoint
echo "Testing health endpoint..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/wp-admin/admin-ajax.php?action=health-check")
if [ "${HTTP_CODE}" != "200" ]; then
  echo "WARNING: Health check returned HTTP ${HTTP_CODE}"
fi

# Test SSL certificate
echo "Testing SSL certificate..."
if ! echo | openssl s_client -connect "${BASE_URL#https://}" -servername "${BASE_URL#https://}" 2>/dev/null | grep -q "Verify return code: 0"; then
  echo "WARNING: SSL certificate verification failed"
fi

echo "Smoke tests completed successfully"

