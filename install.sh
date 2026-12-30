#!/bin/bash

set -Eeuo pipefail

# Install dependencies (user data runs as root)
dnf update -y
dnf install -y git golang

# Allow Go to auto-download the toolchain required by go.mod
export GOTOOLCHAIN=auto

# Prepare application directory (and Go module cache) owned by ec2-user
install -d -o ec2-user -g ec2-user /home/ec2-user
install -d -o ec2-user -g ec2-user /home/ec2-user/go/pkg/mod

# Clone repository as ec2-user
runuser -u ec2-user -- git clone \
  https://github.com/Aloofhoneybee/go-http-server.git \
  /home/ec2-user/go-http-server

# Build application as ec2-user
runuser -u ec2-user -- bash -c '
  export GOTOOLCHAIN=auto
  cd /home/ec2-user/go-http-server
  go build -o server .
'

# Create systemd service
cat >/etc/systemd/system/go-server.service <<'EOF'
[Unit]
Description=Go HTTP Server
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/home/ec2-user/go-http-server
ExecStart=/home/ec2-user/go-http-server/server
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Activate service
systemctl daemon-reload
systemctl enable --now go-server
