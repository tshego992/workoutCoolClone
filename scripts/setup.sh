#!/bin/sh
set -e

echo "Applying Prisma schema..."
if npx prisma migrate deploy; then
  echo "✔ prisma migrate deploy succeeded"
else
  echo "⚠ migrate deploy failed — falling back to prisma db push for a fresh schema"
  npx prisma db push
fi

echo "Generating Prisma client..."
npx prisma generate

if [ "$SEED_SAMPLE_DATA" = "true" ]; then
  echo "Seeding sample data..."
  if [ -f "./data/all-exercises.csv" ]; then
    npx tsx import-exercises-with-attributes.ts ./data/sample-exercises.csv
  else
    echo "No all-exercises.csv found, skipping."
  fi
else
  echo "Skipping sample data import."
fi

echo "Starting app..."
exec "$@"   # runs CMD from Dockerfile (pnpm start)
