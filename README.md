# Linux Fundamentals Semester Project
## Deploy and Harden a Portfolio Website on AWS

A personal portfolio website deployed on Ubuntu 24.04 EC2 using Docker and Nginx.

## Technology Stack
- AWS EC2
- Ubuntu 24.04
- Docker
- Nginx
- Bash
- Git and GitHub
- UFW
- Lynis

## Project Structure
- site/ - Portfolio website files and health endpoint.
- scripts/ - Deployment, health-check and backup scripts.
- evidence/ - Security and requirement evidence.
- Dockerfile - Builds the Nginx website image.
- .dockerignore - Excludes unnecessary Docker build files.
- .gitignore - Excludes secrets and generated files.

## Build and Run
Run these commands on the Ubuntu EC2 server from the project directory.

Build the image:
docker build -t mysite:1.2 .

Run the container:
docker run -d --name portfolio --restart unless-stopped -p 80:80 mysite:1.2

Website:
http://16.178.151.130

## Deployment Scripts
Set script permissions:
chmod 750 scripts/*.sh

Deploy:
./scripts/deploy.sh

Check website health:
./scripts/healthcheck.sh

Create a backup:
./scripts/backup.sh

## Scheduled Tasks
- Website health check every five minutes.
- Website backup daily at 02:00.
- Server timezone: Asia/Karachi.
- Execution output recorded in project logs.

## Security Hardening
1. System package updates and unattended security upgrades.
2. SSH root login disabled.
3. SSH password authentication disabled.
4. Public-key authentication enabled.
5. UFW configured with default-deny incoming traffic.
6. Only required SSH and HTTP ports allowed.
7. AWS security group restricts SSH to the administrator's IP.
8. Unused ModemManager service removed.
9. SSH login activity reviewed using system logs.
10. Private SSH key stored outside the project.
11. Deployment scripts assigned restrictive permissions.
12. Lynis system audit performed.
13. apt-listchanges installed as a selected Lynis improvement.

## Evidence
The evidence directory contains requirement summaries and service comparison records. Detailed Lynis logs are retained locally for the project report and excluded from version control.

## GitHub Repository
https://github.com/hamdarashid/linuxProject
