# Terraform Mini Project: VPC Peering (AWS + Terraform)

Creates 2 VPCs (10.0.0.0/16 and 20.0.0.0/16), a subnet in each, Internet Gateways,
Route Tables, a VPC Peering connection, peering routes, and (optionally) 2 test EC2 instances.

## Structure
```
terraform-vpc-peering/
├── provider.tf       # AWS provider + region
├── variables.tf      # Input variables
├── main.tf           # All resources (Steps 4-10 + test EC2)
├── outputs.tf        # IDs and IPs after apply
└── terraform.tfvars  # Your values
```

## Steps
1. Install Terraform, AWS CLI, VS Code
2. `aws configure`  (Access Key, Secret Key, region ap-south-1, output json)
3. Open this folder in VS Code terminal, then run:
```
terraform init
terraform validate
terraform plan
terraform apply        # type: yes
```
4. Verify in AWS Console: VPC Dashboard, Peering Connections, Route Tables, Subnets
5. Test connectivity (Step 16):
```
terraform output                     # note the public/private IPs
ssh -i yourkey.pem ec2-user@<ec2_1_public_ip>
ping <ec2_2_private_ip>              # replies = peering works
```
6. Clean up (avoid charges):
```
terraform destroy      # type: yes
```

## Notes
- Free tier: only t3.micro (default) or t2.micro are allowed. Free tier gives ~750 EC2 hours/month in total, so 2 instances running 24/7 would exceed it. Run `terraform destroy` right after testing.
- To SSH, create a key pair in EC2 > Key Pairs and set `key_name` in terraform.tfvars.
- Set `my_ip_cidr` to your own IP (x.x.x.x/32) instead of 0.0.0.0/0.
- Set `create_test_instances = false` to build only the networking.
- Peering is NOT transitive and CIDR blocks must not overlap.
