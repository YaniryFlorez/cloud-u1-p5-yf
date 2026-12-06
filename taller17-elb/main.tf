provider "aws" {
  region = var.region
}

//Crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"               #nombre del security group
  description = "Security group para mi instancia de Terraform" #descripcion del security group
  vpc_id      = "vpc-06c83734998c3a19a"                         #ID del VPC donde se creará el security group
}

//Crear el security group ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"                   #nombre del security group
  description = "Security group para mi load balancer de Terraform" #descripcion del security group
  vpc_id      = "vpc-06c83734998c3a19a"                             #ID del VPC donde se creará el security group
}

# Reglas SG Instancias EC2

# Entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

# Entrada HTTP (puerto 80) únicamente para ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

# Salida All Traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}


# Reglas SG ELB

# Entrada HTTP (puerto 80)
resource "aws_vpc_security_group_ingress_rule" "entrada_http_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Salida HTTP (puerto 80)
resource "aws_vpc_security_group_egress_rule" "salida_http_elb_a_ec2" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

# Creación de las tres instancias EC2

resource "aws_instance" "mi_instancia_elb" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id         # AMI de Amazon Linux 2023
  instance_type          = var.tipo_instancia # t2.medium
  key_name               = var.nombre_llave   # mi-par-claves-elb
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]

  tags = {
    Name = "Mi Instancia ELB - ${count.index + 1}"
  }
}