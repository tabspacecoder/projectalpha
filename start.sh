#!/bin/bash

export AWS_ACCESS_KEY_ID=
export AWS_SECRET_ACCESS_KEY=
export AWS_STORAGE_BUCKET_NAME=
export AWS_S3_REGION_NAME=ap-south-1

# Apply database migrations
echo "🛠Running makemigrations and migrate..."
uv run python manage.py makemigrations
uv run python manage.py migrate

# Start Django dev server
echo "🚀 Starting Django server..."
uv run python manage.py runserver 0.0.0.0:8000 &

# Start frontend (Vite/CRA dev server)
echo "🌐 Starting Node dev server..."
cd UI
npm run dev -- --host 0.0.0.0
