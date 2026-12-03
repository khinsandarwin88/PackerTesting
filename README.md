# Fake Service Golden AMIs & Terraform Deployment

Builds three service-specific Ubuntu 24.04 AMIs (`customer`, `account`, and `statement`) running `nicholasjackson/fake-service:v0.23.1` in `eu-west-1` with HashiCorp Packer, then provisions EC2 instances chained via `UPSTREAM_URIS` using Terraform.

## Repository Structure

* `README.md`
* `.gitignore`
* `amis/`
  * `fake-service.pkr.hcl`
  * `variables.pkr.hcl`
  * `variables.pkrvars.hcl`
* `fake-service/`
  * `main.tf`
  * `providers.tf`
  * `variables.tf`

## `.gitignore` (Place at Repository Root)

.terraform/
*.tfstate
*.tfstate.*
.tool-versions
.DS_Store

## Prerequisites

* AWS CLI configured with credentials for `eu-west-1`
* HashiCorp Packer (`>= 1.3.0` Amazon plugin)
* Terraform (`>= 1.5.0`)

## Step 1: Build Golden AMIs with Packer

Navigate to the `amis/` directory and build the AMIs:

cd amis
packer init .
packer validate -var-file="variables.pkrvars.hcl" .
packer build -var-file="variables.pkrvars.hcl" .

Update the AMI IDs in `fake-service/variables.tf` with the newly generated IDs from the Packer output.

## Step 2: Provision Infrastructure with Terraform

Navigate to the `fake-service/` directory and deploy the security group and EC2 instances (`customer` -> `account` -> `statement`):

cd ../fake-service
terraform init
terraform apply

## Step 3: Verify the Service Chain

Open the Fake Service UI in a browser using the `customer_public_ip` output:

http://<customer_public_ip>:9001/ui/

Click **Go** to trigger a request across `customer` (`:9001`), `account` (`:9002`), and `statement` (`:9003`) and verify HTTP `200` responses.

## Cleanup and Push to GitHub

Push changes from the repository root to `https://github.com/khinsandarwin88/PackerTesting`:

git add .
git commit -m "Update README and deployment files"
git push origin main

Destroy the Terraform-managed resources when finished:

cd fake-service
terraform destroy