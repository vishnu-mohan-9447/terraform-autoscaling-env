output "vpc_id" {
  description = "ID of the cursor-vpc VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway"
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_gateway_public_ip" {
  description = "Elastic IP address assigned to the NAT gateway"
  value       = aws_eip.nat.public_ip
}

output "alb_dns_name" {
  description = "DNS name of the application load balancer"
  value       = aws_lb.app.dns_name
}

output "alb_arn" {
  description = "ARN of the application load balancer"
  value       = aws_lb.app.arn
}

output "alb_target_group_arn" {
  description = "ARN of the application target group"
  value       = aws_lb_target_group.app.arn
}

output "autoscaling_group_name" {
  description = "Name of the application Auto Scaling group"
  value       = aws_autoscaling_group.app.name
}

output "application_url" {
  description = "URL to reach the Java application through the load balancer"
  value       = "http://${aws_lb.app.dns_name}"
}

output "private_ec2_security_group_id" {
  description = "Security group ID attached to private application instances"
  value       = aws_security_group.private_ec2.id
}

output "alb_security_group_id" {
  description = "Security group ID attached to the application load balancer"
  value       = aws_security_group.alb.id
}

output "ssm_connect_hint" {
  description = "Use this command pattern to connect to an instance via SSM Session Manager"
  value       = "aws ec2 describe-instances --filters \"Name=tag:aws:autoscaling:groupName,Values=${aws_autoscaling_group.app.name}\" --query \"Reservations[].Instances[?State.Name=='running'].InstanceId\" --output text | xargs -n1 aws ssm start-session --target"
}
