# Built by Abiodun Michael Oludele - Cloud & DevOps Engineer, Lagos, Nigeria· 
[LinkedIn](https://www.linkedin.com/in/abiodun-oludele-51728a252) · [GitHub](https://github.com/Yomi-Tech-Life)

# Three-Tier AWS Application Infrastructure

This repository contains Terraform configuration for a small three-tier web
application environment on AWS. It provisions a public entry point, private
application servers, and a private MySQL database, along with the network and
security resources those tiers need.

## Architecture

```text
Internet
   |
   v
Application Load Balancer (public subnets, HTTP/80)
   |
   v
Auto Scaling Group (private application subnets)
   |
   v
Amazon RDS for MySQL (private database subnets)
```

- **Network:** A VPC with two public subnets, two private application subnets,
  and two private database subnets across available Availability Zones.
- **Internet access:** An Internet Gateway serves the public subnets. A NAT
  Gateway in a public subnet lets private application instances make outbound
  connections; database subnets have no default internet route.
- **Web tier:** An internet-facing Application Load Balancer listens on HTTP
  port 80 and forwards requests to an Auto Scaling Group in the private
  application subnets. The health check uses `/health`.
- **Application tier:** EC2 instances use the latest matching Amazon Linux 2023
  x86_64 AMI. The launch script installs Apache and PHP and serves a basic page
  showing the instance hostname and configured database host. The Auto Scaling
  Group targets 70% average CPU utilization.
- **Database tier:** A private, encrypted, single-AZ MySQL 8.0 RDS instance is
  created with 20 GiB of `gp3` storage and one day of automated backup
  retention. The database security group allows MySQL traffic only from the
  application security group.

> **Application scope:** The included PHP page displays the database host but
> does not connect to or query the database. This repository provisions the
> database and network access; it does not currently implement application
> database operations.

## Prerequisites

- An AWS account and credentials configured for the AWS CLI, an environment
  supported by the AWS provider, or another standard AWS credential source.
- Permissions to create and manage the AWS resources listed above.
- Terraform `>= 1.6.4`.
- An AWS region with at least two available Availability Zones and support for
  the selected EC2 and RDS instance types.

The provider constraint is AWS provider `~> 5.0`. The default region is
`us-east-1`.

## Configure

Copy the example variables file and edit the local copy:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set `db_password` in `terraform.tfvars` to a strong password. RDS rejects
passwords containing `/`, `@`, `"`, or spaces. Do not commit `terraform.tfvars`
or share the password.

The `.gitignore` excludes `.tfvars` files, Terraform state files, and the local
`.terraform/` directory. The example file contains a placeholder and is safe to
commit. Terraform state may contain sensitive values, so protect it as
confidential data and use an appropriately secured remote backend for
collaborative or production use.

### Main variables

| Variable | Default | Description |
| --- | --- | --- |
| `aws_region` | `us-east-1` | AWS region for the deployment. |
| `project_name` | `three-tier-app` | Prefix used to name resources. |
| `environment` | `production` | Environment tag applied to selected resources. |
| `vpc_cidr` | `10.0.0.0/16` | VPC IPv4 CIDR block. |
| `app_instance_type` | `t3.small` | EC2 instance type for application servers. |
| `app_instance_count` | `2` | Desired and minimum Auto Scaling Group capacity; maximum is twice this value. |
| `db_instance_class` | `db.t4g.micro` | RDS instance class. |
| `db_name` | `appdb` | Initial MySQL database name. |
| `db_username` | `dbadmin` | RDS master username. |
| `db_password` | *(required)* | RDS master password; provide it in the ignored local `terraform.tfvars`. |

Defaults and available instance types do not guarantee Free Tier eligibility or
free usage. AWS eligibility, quotas, and charges depend on the account, region,
and current AWS terms. In particular, NAT Gateways, load balancers, EC2, and RDS
can incur charges. Review the AWS pricing for your region and your Terraform
plan before deployment.

## Deploy

Run these commands from the repository directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan carefully before approving `terraform apply`. The deployment
creates billable AWS resources.

After deployment, retrieve the application URL:

```bash
terraform output alb_url
```

The URL uses HTTP. HTTPS/TLS is not configured in this project.

Other useful outputs:

```bash
terraform output vpc_id
terraform output db_endpoint
terraform output db_name
terraform output app_security_group_id
```

## Clean up

To remove the infrastructure when it is no longer needed:

```bash
terraform destroy
```

Review the proposed deletions and approve only if you intend to remove the
resources. The RDS configuration requests a final snapshot on deletion; retain
or remove that snapshot according to your backup and cost requirements.

## Repository files

| File | Purpose |
| --- | --- |
| `provider.tf` | Terraform and AWS provider version requirements and region. |
| `variable.tf` | Input variable definitions and defaults. |
| `vpc.tf` | VPC, subnets, gateways, routes, and associations. |
| `security.tf` | Security groups for the load balancer, application, and database tiers. |
| `alb.tf` | Application Load Balancer, listener, target group, and health check. |
| `app.tf` | AMI lookup, launch template, Auto Scaling Group, and CPU scaling policy. |
| `database.tf` | RDS subnet group and MySQL database instance. |
| `user-data.sh` | EC2 bootstrap script that installs Apache/PHP and serves the sample page. |
| `output.tf` | Useful infrastructure outputs. |
| `terraform.tfvars.example` | Safe starting point for local input variables. |
