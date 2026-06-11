# Web Server Security Group

resource "aws_security_group" "web_sg" {

  name        = "web-sg"
  description = "Security group for TravelMemory Web Server"
  vpc_id      = aws_vpc.main.id

  # SSH from local host IP only

  ingress {

    description = "SSH from my workstation"

    from_port = 22
    to_port   = 22

    protocol = "tcp"

    cidr_blocks = [
      var.my_ip
    ]
  }

  # HTTP

  ingress {

    description = "HTTP"

    from_port = 80
    to_port   = 80

    protocol = "tcp"

    cidr_blocks = [
      "0.0.0.0/0"
    ]
  }

  # HTTPS

  ingress {

    description = "HTTPS"

    from_port = 443
    to_port   = 443

    protocol = "tcp"

    cidr_blocks = [
      "0.0.0.0/0"
    ]
  }

  # Outbound

  egress {

    from_port = 0
    to_port   = 0

    protocol = "-1"

    cidr_blocks = [
      "0.0.0.0/0"
    ]
  }

  tags = {
    Name = "travelmemory-web-sg"
  }
}

# Database Security Group

resource "aws_security_group" "db_sg" {

  name        = "db-sg"
  description = "Security group for MongoDB Server"
  vpc_id      = aws_vpc.main.id

  # MongoDB only from Web Server

  ingress {

    description = "MongoDB from Web Server"

    from_port = 27017
    to_port   = 27017

    protocol = "tcp"

    security_groups = [
      aws_security_group.web_sg.id
    ]
  }
  ingress {

    description = "SSH from Web Server"

    from_port = 22
    to_port   = 22

    protocol = "tcp"

    security_groups = [
      aws_security_group.web_sg.id
    ]
  }

  # Outbound

  egress {

    from_port = 0
    to_port   = 0

    protocol = "-1"

    cidr_blocks = [
      "0.0.0.0/0"
    ]
  }

  tags = {
    Name = "travelmemory-db-sg"
  }
}
