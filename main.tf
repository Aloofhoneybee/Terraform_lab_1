resource "aws_instance" "lab_1" {
  ami                         = "ami-0e438651e64475b53"
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.test_sub.id
  key_name                    = aws_key_pair.lab_key.key_name
  vpc_security_group_ids      = [aws_security_group.allow_tcp.id]
  tags = {
  Name = "lab 1" }
}

resource "aws_key_pair" "lab_key" {
  key_name   = "my-lab-key"
  public_key = file("~/.ssh/aws_lab.pub")
}
resource "aws_vpc" "vpc_1" {
  cidr_block = "10.0.0.0/16"
}


resource "aws_subnet" "test_sub" {
  vpc_id     = aws_vpc.vpc_1.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_route_table" "test_route" {
  vpc_id = aws_vpc.vpc_1.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet.id
  }

}
resource "aws_route_table_association" "test_route1" {
  subnet_id      = aws_subnet.test_sub.id
  route_table_id = aws_route_table.test_route.id
}


resource "aws_internet_gateway" "internet" {
  vpc_id = aws_vpc.vpc_1.id
}

resource "aws_security_group" "allow_tcp" {
  name        = "allow_tcp"
  description = "Allow Tcp inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.vpc_1.id

  tags = {
    Name = "allow_tcp"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_tcp" {
  security_group_id = aws_security_group.allow_tcp.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}


resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_tcp.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

