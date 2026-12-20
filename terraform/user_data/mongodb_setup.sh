#!/bin/bash
set -euxo pipefail

amazon-linux-extras install docker -y
systemctl enable docker
systemctl start docker

docker volume create mongodb_data

docker run -d \
  --name mongodb \
  --restart unless-stopped \
  -p 27017:27017 \
  -v mongodb_data:/data/db \
  -e MONGO_INITDB_ROOT_USERNAME="${mongo_root_username}" \
  -e MONGO_INITDB_ROOT_PASSWORD="${mongo_root_password}" \
  mongo:8.0