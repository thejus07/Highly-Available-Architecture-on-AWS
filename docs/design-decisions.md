# Design Decisions — Highly Available Architecture

## Goal
Provide a resilient, highly available architecture using AWS managed services while keeping cost moderate for demo purposes.

## Key choices
- **Multi-AZ**: EC2 instances distributed across two AZs and RDS configured as Multi-AZ to ensure continued operation during an AZ outage.
- **Auto Scaling**: ASG for horizontal scaling and self-healing; maintains minimum healthy instances.
- **ALB**: Application Load Balancer for health checks and intelligent routing; separates LB from compute for easier scaling.
- **Infrastructure as Code**: CloudFormation & Terraform examples included to show repeatable deployments and CI/CD friendliness.
- **Monitoring & Observability**: CloudWatch alarms and logs are critical; enable dashboards and central logging for production.
- **Security**: Least-privilege IAM policies, encrypted storage, and security groups used to limit network exposure.

## Limitations / TODOs
- CloudFormation template uses an example AMI and plaintext DB credentials — replace before production.
- Terraform example is simplified; consider adding ALB, target group, and Route53 in a complete deployment.
- Add CloudFront + S3 origin, Route53 health checks, and cross-region replication for robust DR.
