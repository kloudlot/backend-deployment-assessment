#!/bin/bash
set -euxo pipefail

dnf update -y || yum update -y

amazon-linux-extras install docker -y
systemctl enable docker
systemctl start docker

usermod -aG docker ec2-user

mkdir -p /usr/local/lib/docker/cli-plugins

ARCH=$(uname -m)
if [ "$ARCH" = "aarch64" ]; then
  COMPOSE_ARCH="aarch64"
else
  COMPOSE_ARCH="x86_64"
fi

curl -SL \
  "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-${COMPOSE_ARCH}" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose

chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

docker compose version