output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnets" {
  description = "Every subnet's ID and address range."
  value       = { for key, subnet in aws_subnet.this : key => { id = subnet.id, cidr = subnet.cidr_block } }
}
