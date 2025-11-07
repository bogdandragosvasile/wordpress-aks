#!/bin/bash
set -euo pipefail

echo "Running linting checks..."

# Terraform linting
if command -v terraform &> /dev/null; then
  echo "Linting Terraform files..."
  cd terraform
  terraform fmt -check -diff
  terraform init -backend=false
  terraform validate
  cd ..
fi

# Helm linting
if command -v helm &> /dev/null; then
  echo "Linting Helm charts..."
  helm lint helm/wordpress
fi

# YAML linting
if command -v yamllint &> /dev/null; then
  echo "Linting YAML files..."
  yamllint -d relaxed .
fi

# Shell script linting
if command -v shellcheck &> /dev/null; then
  echo "Linting shell scripts..."
  find scripts -name "*.sh" -exec shellcheck {} \;
fi

# PHP linting
if command -v php &> /dev/null && [ -f "composer.json" ]; then
  echo "Linting PHP files..."
  composer install --no-interaction --prefer-dist --optimize-autoloader
  if [ -f "vendor/bin/phpcs" ]; then
    vendor/bin/phpcs --standard=PSR12 src/ || true
  fi
fi

echo "Linting completed successfully"

