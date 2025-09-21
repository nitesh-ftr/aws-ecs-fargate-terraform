## ECS with Fargate | Demonstration of Platform Engineering & DevOps Using Terraform 

1. Architecture Diagram (`recomend-cloud-architecture.pdf`)
2. Dockerfile (`app/Dockerfile`)
# Additional Aspects
3. Terraform Config to provision VPC setup and Network
4. GitHub Workflow (Example Workflow for ECS Deployment where ECS already exists)
5. Documentation on Design Choices (Find Below)
6. High Level thinking on Automated Tests

### Documentation on Design Choices
[recomend-cloud-architecture.pdf](recomend-cloud-architecture.pdf)
![RecommendCloudArch.png](CloudArchitecture.png)

1. Using 3 Availability Zones provides high availability for the application
2. Using Application Load Balancer to expose application to Internet Users
3. Using CloudFront for CDN (for Faster Load of Website)
4. Using WAF (Web Access Firewall) to setup firewall rules for our application accessibility.
5. Using Route53 Hosted Zone for DNS records.
6. Using Cognito IDP for Identity Provider for Our Users
7. Using RDS (Probably Postgres), We can also choose a NoSQL Database like DocumentDB as well. 
8. CloudWatch for Logging and Monitoring. We can choose more sophisticated tools for observability like Dynatrace or Datadog or others.
9. Using EKS with Managed Node Groups to control nodes and their autoscaling (We Can use Fargate also, however in my personal experience Fargate can take about 5 minutes for node to actually join the cluster)
We can use Ingress Controller like Nginx inside EKS to host our application. 

### High Level thinking on Automated Tests
1. Making sure Developer has Unit Test Coverage (Implementing Code Scan such as Sonarqube)
2. Running Unit Tests (Automating Unit Tests as a PR checks or making it mandatory in Continuous Integration Workflow)
3. Regression Tests (Making sure that changes we are deploying are not breaking the existing or new features to break). 
This is something to be acheived with the whole team in the project, which includes Developer, Tester (QA Experts), DevOps and Product Owners.
4. Load Testing (Writing Custom Load Test applications or using existing tools to perform stress/load tests with synthetic data)