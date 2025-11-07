#!/bin/bash
set -euo pipefail

ENVIRONMENT=${1:-production}
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups/wordpress"
BACKUP_FILE="${BACKUP_DIR}/wordpress_${ENVIRONMENT}_${TIMESTAMP}.sql"

# Load environment variables
source .env.${ENVIRONMENT} 2>/dev/null || true

# Ensure backup directory exists
mkdir -p "${BACKUP_DIR}"

echo "Starting WordPress database backup for ${ENVIRONMENT}..."

# Get MySQL credentials from Key Vault or environment
DB_HOST=${WORDPRESS_DB_HOST:-${MYSQL_HOST}}
DB_USER=${WORDPRESS_DB_USER:-${MYSQL_USER}}
DB_PASSWORD=${WORDPRESS_DB_PASSWORD:-${MYSQL_PASSWORD}}
DB_NAME=${WORDPRESS_DB_NAME:-wordpress}

# Perform backup
mysqldump \
  -h "${DB_HOST}" \
  -u "${DB_USER}" \
  -p"${DB_PASSWORD}" \
  --single-transaction \
  --routines \
  --triggers \
  "${DB_NAME}" > "${BACKUP_FILE}"

# Compress backup
gzip "${BACKUP_FILE}"
BACKUP_FILE="${BACKUP_FILE}.gz"

# Upload to Azure Blob Storage if configured
if [ -n "${AZURE_STORAGE_ACCOUNT:-}" ]; then
  az storage blob upload \
    --account-name "${AZURE_STORAGE_ACCOUNT}" \
    --container-name backups \
    --name "wordpress/${ENVIRONMENT}/$(basename ${BACKUP_FILE})" \
    --file "${BACKUP_FILE}" \
    --auth-mode login
fi

# Cleanup old backups (keep last 30 days)
find "${BACKUP_DIR}" -name "wordpress_${ENVIRONMENT}_*.sql.gz" -mtime +30 -delete

echo "Backup completed: ${BACKUP_FILE}"
echo "Backup size: $(du -h ${BACKUP_FILE} | cut -f1)"

