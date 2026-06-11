# TravelMemory Deployment Automation and Monitoring Project

## Project Overview

This project demonstrates the automated provisioning, configuration, and deployment of the TravelMemory application using Terraform, Ansible, MongoDB, Node.js, PM2, and Nginx on AWS.

The solution provisions the complete infrastructure, configures the servers automatically, deploys the application, and validates end-to-end functionality.

---

# Architecture

```text
Internet
    |
    v
+-----------------------------+
| Web Server EC2              |
|-----------------------------|
| Ubuntu 24.04               |
| Nginx                      |
| React Frontend             |
| Node.js Backend            |
| PM2 Process Manager        |
+-------------+---------------+
              |
              |
              v
+-----------------------------+
| Database Server EC2         |
|-----------------------------|
| Ubuntu 24.04               |
| MongoDB 7.0                |
| Authentication Enabled     |
+-----------------------------+
```

---

# Technology Stack

| Component                   | Technology   |
| --------------------------- | ------------ |
| Cloud Provider              | AWS          |
| Infrastructure Provisioning | Terraform    |
| Configuration Management    | Ansible      |
| Database                    | MongoDB 7.0  |
| Backend                     | Node.js      |
| Frontend                    | React        |
| Process Manager             | PM2          |
| Reverse Proxy               | Nginx        |
| Operating System            | Ubuntu 24.04 |

---

# Project Structure

```text
TravelMemory/
│
├── terraform/
│   ├── provider.tf
│   ├── vpc.tf
│   ├── ec2.tf
│   ├── security-groups.tf
│   ├── outputs.tf
│   └── variables.tf
│
├── ansible/
│   ├── inventory.ini
│   ├── site.yml
│   ├── group_vars/
│   └── roles/
│       ├── common/
│       ├── mongodb/
│       └── webserver/
│
├── backend/
├── frontend/
│
├── screenshots/
│
└── README.md
```

---

# Infrastructure Provisioning using Terraform

## Initialize Terraform

```bash
terraform init
```

## Validate Configuration

```bash
terraform validate
```

## Review Execution Plan

```bash
terraform plan
```

## Create Infrastructure

```bash
terraform apply
```

## Retrieve Outputs

```bash
terraform output
```

Example Output:

```text
web_public_ip
web_private_ip
db_private_ip
```

---

# SSH Configuration

Update SSH configuration after deployment.

```text
Host web
    HostName <WEB_PUBLIC_IP>
    User ubuntu
    IdentityFile <PATH_TO_KEY>

Host db
    HostName <DB_PRIVATE_IP>
    User ubuntu
    IdentityFile <PATH_TO_KEY>
    ProxyJump web
```

Verify access:

```bash
ssh web
ssh db
```

---

# Ansible Configuration

## Verify Connectivity

```bash
ansible all -m ping
```

Expected:

```text
web | SUCCESS
db  | SUCCESS
```

## Execute Playbook

```bash
ansible-playbook site.yml
```

Playbook Roles:

### Common Role

Installs:

* curl
* git
* unzip
* vim
* ufw

### MongoDB Role

Installs:

* MongoDB 7.0
* Repository configuration
* MongoDB service

### Webserver Role

Installs:

* Node.js
* PM2
* Application source code

---

# MongoDB Configuration

## Create Admin User

```javascript
use admin

db.createUser({
  user: "admin",
  pwd: "<admin_password>",
  roles: [
    {
      role: "root",
      db: "admin"
    }
  ]
})
```

## Create Application User

```javascript
use travelmemory

db.createUser({
  user: "traveluser",
  pwd: "<mongodb_password>",
  roles: [
    {
      role: "readWrite",
      db: "travelmemory"
    }
  ]
})
```

## Enable Authentication

File:

```text
/etc/mongod.conf
```

Configuration:

```yaml
security:
  authorization: enabled
```

## Allow Remote Access

```yaml
net:
  port: 27017
  bindIp: 0.0.0.0
```

Restart:

```bash
sudo systemctl restart mongod
```

---

# Backend Deployment

Create environment file:

```bash
PORT=3001

MONGO_URI=mongodb://traveluser:TravelMemory%40123@<DB_PRIVATE_IP>:27017/travelmemory?authSource=travelmemory
```

Install dependencies:

```bash
cd backend

npm install
```

Start application:

```bash
pm2 start index.js --name travelmemory-backend
```

Verify:

```bash
pm2 status
```

Test:

```bash
curl http://localhost:3001/hello
```

Expected:

```text
Hello World!
```

---

# Frontend Deployment

Create environment file:

```bash
REACT_APP_BACKEND_URL=http://<WEB_PUBLIC_IP>:3001
```

Install dependencies:

```bash
npm install
```

Build:

```bash
npm run build
```

---

# Nginx Configuration

Create configuration:

```nginx
server {
    listen 80;
    server_name _;

    root /opt/travelmemory/frontend/build;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

Enable configuration:

```bash
sudo nginx -t

sudo systemctl restart nginx
```

Verify:

```bash
sudo systemctl status nginx
```

---

# Security Group Configuration

The frontend communicates directly with the backend on port 3001.

Additional rule added:

| Port | Protocol | Source              |
| ---- | -------- | ------------------- |
| 3001 | TCP      | Developer Public IP |

---

# Validation

## Application Access

```text
http://<WEB_PUBLIC_IP>
```

Validation steps:

1. Open application
2. Navigate to Add Experience
3. Enter trip details
4. Submit record
5. Verify record is visible in UI

---

# Database Verification

Connect to MongoDB:

```bash
mongosh -u admin -p Admin@123 --authenticationDatabase admin
```

Verify:

```javascript
use travelmemory

db.tripdetails.find().pretty()
```

Successful output confirms end-to-end connectivity.

---

# Problems Encountered and Resolutions

## Issue 1: Ansible Unable to Connect to Database Server

### Error

```text
Permission denied (publickey)
```

### Root Cause

Database server was located in a private subnet.

### Resolution

Configured SSH ProxyJump:

```text
Host db
    ProxyJump web
```

---

## Issue 2: MongoDB Repository Failure on Ubuntu 24.04

### Error

```text
Repository does not have a Release file
```

### Root Cause

MongoDB repository for Ubuntu Noble was unavailable.

### Resolution

Used MongoDB Jammy repository:

```text
https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse
```

---

## Issue 3: MongoDB Not Reachable from Backend

### Error

```text
MongoServerSelectionError
ECONNREFUSED
```

### Root Cause

MongoDB listening on localhost only.

### Resolution

Changed:

```yaml
bindIp: 127.0.0.1
```

to:

```yaml
bindIp: 0.0.0.0
```

---

## Issue 4: MongoDB Authentication Failure

### Root Cause

Authentication was not enabled.

### Resolution

Configured:

```yaml
security:
  authorization: enabled
```

Created:

* Admin user
* Application user

---

## Issue 5: Frontend Unable to Save Records

### Root Cause

Port 3001 blocked by AWS Security Group.

### Resolution

Added inbound rule:

```text
TCP 3001
Source: Developer Public IP
```

---

## Issue 6: Application Failure After Infrastructure Recreation

### Root Cause

New EC2 instances received different IP addresses.

### Resolution

Updated:

* SSH configuration
* Backend MongoDB connection string
* Frontend environment variables

Rebuilt frontend application.

---

# Screenshots


```text
screenshots/
├── terraform-apply.png
├── terraform-output.png
├── ssh-web.png
├── ssh-db.png
├── ansible-ping.png
├── ansible-playbook.png
├── mongodb-running.png
├── pm2-status.png
├── nginx-status.png
├── frontend-home.png
├── add-experience.png
├── trip-created.png
├── mongodb-data.png
```


```markdown
![Terraform Apply](screenshots/terraform-apply1.png)
![Terraform Apply](screenshots/terraform-apply2.png)
![Terraform Apply](screenshots/terraform-apply3.png)

![Terraform Output](screenshots/terraform-output.png)

![Ansible Playbook](screenshots/ansible-playbook1.png)
![Ansible Playbook](screenshots/ansible-playbook2.png)
![Ansible Playbook](screenshots/ansible-ping.png)

![PM2 Status](screenshots/pm2-status.png)

![Application Home](screenshots/frontend-home1.png)
![Application Home](screenshots/frontend-home2.png)
![Application Home](screenshots/frontend-home3.png)

![MongoDB Data](screenshots/mongodb-status.png)
![MongoDB Data](screenshots/mongodb-user-create.png)
![MongoDB Data](screenshots/mongodb-data.png)
```

---

# Resource Cleanup

Destroy infrastructure after project completion:

```bash
terraform destroy
```

![Terraform destroy](screenshots/terraform-destroy1.png)
![Terraform destroy](screenshots/terraform-destroy2.png)
![Terraform destroy](screenshots/terraform-destroy3.png)

Verified that the resources are removed.

---

# Conclusion

The project successfully automated infrastructure provisioning, server configuration, database deployment, application deployment, and validation using Terraform and Ansible on AWS. End-to-end functionality was verified by creating travel records through the application and validating persistence in MongoDB.

