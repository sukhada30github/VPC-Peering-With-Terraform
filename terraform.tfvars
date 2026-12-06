region            = "ap-south-1"
availability_zone = "ap-south-1a"

vpc1_cidr    = "10.0.0.0/16"
vpc2_cidr    = "20.0.0.0/16"
subnet1_cidr = "10.0.1.0/24"
subnet2_cidr = "20.0.1.0/24"

# Test instances (Step 16)
create_test_instances = true
# "" = auto-pick a Free Tier eligible type (recommended). Or set e.g. "t2.micro" / "t3.micro"
instance_type         = ""

# Put your EC2 key pair name here (create it in EC2 > Key Pairs first), or leave "" to skip
key_name = ""

# Better security: replace with your own public IP, e.g. "103.xx.xx.xx/32"
my_ip_cidr = "0.0.0.0/0"
