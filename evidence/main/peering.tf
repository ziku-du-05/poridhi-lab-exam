# Create a VPC Peering Connection
resource "aws_vpc_peering_connection" "vpc_peering" {
  vpc_id      = aws_vpc.app_vpc.id
  peer_vpc_id = aws_vpc.db_vpc.id
  auto_accept = var.peering_auto_accept

  tags = merge(var.tags, {
    Name = var.peering_name
  })
}

# Update Route Table in App-VPC for VPC Peering
resource "aws_route" "app_vpc_peering_route" {
  route_table_id            = aws_route_table.app_route_table.id
  destination_cidr_block    = aws_vpc.db_vpc.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering.id

}
# VPC Peering Route for DB-VPC
resource "aws_route" "db_vpc_peering_route" {
  route_table_id            = aws_route_table.db_route_table.id
  destination_cidr_block    = aws_vpc.app_vpc.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering.id
}
