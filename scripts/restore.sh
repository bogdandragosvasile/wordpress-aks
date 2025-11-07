#!/bin/bash
set -euo pipefail

ENVIRONMENT=${1:-production}
BACKUP_FILE=${2:-}

if [ -z "${BACKUP_FILE}" ]; then
  echo "Usage: $0 <environment> <backup_file>"
  echo "Available backups:"
  ls -lh /backups/wordpress/wordpress_${ENVIRONMENT}_*.sql.gz 2>/dev/null || echo "No backups found"
  exit 1
fi

# Load environment variables
source .env.${ENVIRONMENT} 2>/dev/null || true

echo "Starting WordPress database restore for ${ENVIRONMENT}..."
echo "Backup file: ${BACKUP_FILE}"

# Get MySQL credentials
DB_HOST=${WORDPRESS_DB_HOST:-${MYSQL_HOST}}
DB_USER=${WORDPRESS_DB_USER:-${MYSQL_USER}}
DB_PASSWORD=${WORDPRESS_DB_PASSWORD:-${MYSQL_PASSWORD}}
DB_NAME=${WORDPRESS_DB_NAME:-wordpress}

# Confirm restore
read -p "This will overwrite the database. Are you sure? (yes/no): " confirm
if [ "${confirm}" != "yes" ]; then
  echo "Restore cancelled"
  exit 1
fi

# Decompress if needed
if [[ "${BACKUP_FILE}" == *.gz ]]; then
  echo "Decompressing backup..."
  gunzip -c "${BACKUP_FILE}" > /tmp/restore.sql
  RESTORE_FILE="/tmp/restore.sql"
else
  RESTORE_FILE="${BACKUP_FILE}"
fi

# Restore database
mysql \
  -h "${DB_HOST}" \
  -u "${DB_USER}" \
  -p"${DB_PASSWORD}" \
  "${DB_NAME}" < "${RESTORE_FILE}"

# Cleanup
if [ -f "/tmp/restore.sql" ]; then
  rm -f /tmp/restore.sql
fi

echo "Database restore completed successfully"

