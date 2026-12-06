output "vpc1_id" {
  description = "ID of VPC-1"
  value       = aws_vpc.vpc1.id
}

output "vpc2_id" {
  description = "ID of VPC-2"
  value       = aws_vpc.vpc2.id
}

output "subnet1_id" {
  value = aws_subnet.subnet1.id
}

output "subnet2_id" {
  value = aws_subnet.subnet2.id
}

output "peering_connection_id" {
  description = "VPC Peering connection ID"
  value       = aws_vpc_peering_connection.peer.id
}

output "peering_status" {
  description = "Should be 'active' after apply"
  value       = aws_vpc_peering_connection.peer.accept_status
}

output "ec2_1_public_ip" {
  description = "Public IP of EC2 in VPC-1 (SSH here)"
  value       = var.create_test_instances ? aws_instance.ec2_1[0].public_ip : null
}

output "ec2_1_private_ip" {
  value = var.create_test_instances ? aws_instance.ec2_1[0].private_ip : null
}

output "ec2_2_public_ip" {
  value = var.create_test_instances ? aws_instance.ec2_2[0].public_ip : null
}

output "ec2_2_private_ip" {
  description = "Ping this private IP from EC2 in VPC-1 to test peering"
  value       = var.create_test_instances ? aws_instance.ec2_2[0].private_ip : null
}

output "instance_type_used" {
  description = "Free Tier instance type that was selected"
  value       = local.instance_type
}
