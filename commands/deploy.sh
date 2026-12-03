#!/bin/bash
set -e
cd /root/src/py-fastapi-homework-5-ec2-deploy-task || exit 1
git fetch origin main
git reset --hard origin/main
docker compose -f docker-compose-prod.yml up -d --build
echo "Deployment completed successfully."
