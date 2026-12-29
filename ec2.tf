# key pair (login)

resource "aws_key_pair" "my_key" {
  key_name   = "terra-key-ansible"
  public_key = file("terra-key-ansible.pub")
}

# VPC & security group

resource "aws_default_vpc" "default" {
  
}

resource "aws_security_group" "my_security_group" {

    name        = "automate-sg"
    description = "Allow SSH and HTTP inbound traffic"
    vpc_id      = aws_default_vpc.default.id #interpolation syntax to reference the default VPC ID
  #inbound rules
    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow SSH inbound traffic"
    }

    ingress {
        
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow HTTP inbound traffic"
    }


    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow all outbound traffic"
    }

    tags = {
        Name = "automate-sg"
    }
}

# ec2 instance

resource "aws_instance" "my_instance" {
    for_each = tomap({
        Akhil-ansible-master="ami-0a0081a88111d4715",#ubuntu
        Akhi-ansible-1="ami-0a0081a88111d4715",#ubuntu
        Akhi-ansible-2="ami-09bbde86093fefc05",#redhat
        Akhi-ansible-3="ami-03bb220679d2049ac",#amazon linux
    })

    depends_on = [ aws_security_group.my_security_group, aws_key_pair.my_key]

    ami           = each.value
    instance_type = "t2.micro"
    key_name      = aws_key_pair.my_key.key_name
    security_groups = [aws_security_group.my_security_group.name]
    root_block_device {
      volume_size = 10
      volume_type = "gp3"
    }

    tags = {
        Name = each.key
    }
  
}
