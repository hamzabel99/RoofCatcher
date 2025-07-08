# RoofRadar – Smart Student Housing Scraper on AWS

**RoofRadar** is an automated AWS-based platform that scrapes student housing websites, detects real-time availability, and notifies users based on their preferences. The system is built on a fully serverless and containerized architecture, with infrastructure-as-code using **Terraform**.

## Architecture Diagram

![RoofRadar Architecture](RoofRadar%20Architecture.png)
---

##  Project Goals

1. Periodically scrape student housing websites  
2. Allow users to register and set their housing preferences  
3. Automatically notify users when matching listings become available  
4. Provision and manage all infrastructure with Terraform  

---

##  System Architecture

### Overview

- **Frontend**: Static website using HTML, CSS, and JavaScript, hosted on Amazon S3 and delivered via CloudFront  
- **Backend**: Containerized Python application with FastAPI, running on ECS Fargate within a private VPC  
- **User Data**: Stored in two DynamoDB tables  
- **Scraping Engine**: Triggered hourly using EventBridge and Lambda, which launches an ECS task  
- **Notifications**: Emails sent via Amazon SES  
- **Monitoring**: Logs centralized in Amazon CloudWatch  

---

##  Main AWS Components

### Frontend

- Static HTML/CSS/JS website hosted on Amazon S3  
- Secured with an ACM SSL certificate  
- Delivered through CloudFront CDN  
- Communicates with the backend via HTTPS API calls  

---

### Backend

- Python application with FastAPI deployed as a container on ECS Fargate  
- ALB (Application Load Balancer) in a public subnet to route traffic to the backend  
- Handles user registration, preference management, and email verification via SES  
- Logs and metrics are stored in CloudWatch  

---

### User Metadata Management

- **PendingUsers** DynamoDB table stores unverified users  
- **ConfirmedUsers** DynamoDB table stores validated users and their housing preferences  
- Upon email confirmation, users are moved from `PendingUsers` to `ConfirmedUsers`  

---

### Scraping Logic

- Every hour, EventBridge triggers a Lambda function  
- The Lambda function reads user preferences from the `ConfirmedUsers` table  
- Then it launches a task on ECS Fargate  
- The ECS task runs a Python scraper (with Selenium) to check availability on housing websites  
- If relevant listings are found, SES sends a personalized email to each matching user  

---

##  Workflow

1. A user visits the website and submits their preferences  
2. Their information is stored in the `PendingUsers` table  
3. After verifying their email, they're moved to the `ConfirmedUsers` table  
4. Every hour, EventBridge triggers a Lambda function  
5. Lambda reads preferences and starts an ECS scraping task  
6. The ECS task scrapes target websites for availability  
7. If matches are found, the system notifies users via SES email  
