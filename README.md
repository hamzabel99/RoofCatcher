# RoofRadar – Smart Student Housing Scraper on AWS

RoofRadar is an automated AWS-based platform that scrapes student housing websites, detects availability in real time, and notifies users based on their preferences. The system is built on a fully serverless and containerized architecture, with infrastructure-as-code using Terraform.

## Architecture Diagram

![RoofRadar Architecture](RoofRadar%20Architecture.png)


---

## Project Goals

1. Periodically scrape student housing websites  
2. Allow users to register and select their preferred residences  
3. Automatically notify users when matching listings become available  
4. Automate infrastructure provisioning using Terraform  

---

## System Architecture

### Overview

- **Frontend**: React app hosted on S3 and delivered through CloudFront  
- **Backend**: Containerized application running on ECS Fargate inside a VPC  
- **User data**: Managed via two DynamoDB tables  
- **Scraping engine**: Triggered hourly via EventBridge and Lambda  
- **Email notifications**: Sent using Amazon SES  
- **Monitoring**: Logs centralized with CloudWatch  

---

## Main AWS Components

### Frontend

- Static React application hosted on Amazon S3  
- Secured with ACM SSL certificate  
- Delivered via CloudFront CDN  
- Communicates with the backend via API calls  

### Backend

- ECS Fargate cluster running in a private subnet  
- Manages user registration and scraping logic  
- Sends verification and welcome emails via SES  
- Application Load Balancer (ALB) in a public subnet for routing  
- CloudWatch Logs used for container monitoring and debugging  

### User Metadata Management

- Two DynamoDB tables:
  - `PendingUsers`: Stores users awaiting email verification  
  - `ConfirmedUsers`: Stores validated users and their preferences  
- Upon email confirmation, data is migrated from `PendingUsers` to `ConfirmedUsers`  

### Scraping Logic

- EventBridge triggers a Lambda function every hour  
- Lambda reads preferences from the `ConfirmedUsers` table  
- It then triggers an ECS task to run the scraping logic  
- Scraper containers search for available listings  
- If any matches are found, users receive personalized alerts via SES  

---

## Workflow

1. A user accesses the website and registers with their preferences  
2. Their metadata is stored in the `PendingUsers` DynamoDB table  
3. After verifying their email, the user is moved to the `ConfirmedUsers` table  
4. Every hour, EventBridge triggers a Lambda function  
5. Lambda fetches preferences and starts an ECS task  
6. The ECS scraper checks websites for available listings  
7. If relevant listings are found, users are notified via email  

---


