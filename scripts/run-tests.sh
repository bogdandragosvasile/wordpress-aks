#!/bin/bash
set -euo pipefail

echo "Running WordPress tests..."

# Check if PHPUnit is available
if [ ! -f "vendor/bin/phpunit" ]; then
  echo "Installing dependencies..."
  composer install --no-interaction --prefer-dist --optimize-autoloader
fi

# Run PHPUnit tests
echo "Running PHPUnit tests..."
vendor/bin/phpunit --configuration phpunit.xml.dist || {
  echo "Tests failed!"
  exit 1
}

# Run static analysis if available
if [ -f "vendor/bin/phpstan" ]; then
  echo "Running PHPStan static analysis..."
  vendor/bin/phpstan analyse --level=5 src/ || true
fi

# Run code style checks if available
if [ -f "vendor/bin/php-cs-fixer" ]; then
  echo "Checking code style..."
  vendor/bin/php-cs-fixer fix --dry-run --diff || true
fi

echo "All tests completed successfully"

