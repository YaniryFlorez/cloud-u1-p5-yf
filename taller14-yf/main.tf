#Configurar proveedor
provider "aws" {
  region = var.region
}

resource "aws_security_group" "mi-sg-instancias-terraform_14" {
  name        = "mi-security-group-instancias-terraform-14"
  description = "Prueba desde terraform"
  vpc_id      = "vpc-06c83734998c3a19a"
}
 
# Crear grupos de seguridad para EFS
resource "aws_security_group" "mi-sg-efs-terraform_14" {
  name        = "mi-security-group-efs-terraform-14"
  description = "Prueba desde terraform"
  vpc_id      = "vpc-06c83734998c3a19a"
}

#Regla de entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-instancias-terraform_14.id
  ip_protocol       = "tcp"
    from_port         = 22
    to_port           = 22
    cidr_ipv4       = "0.0.0.0/0"
}
#Regla de salida 2049
resource "aws_vpc_security_group_egress_rule" "salida_efs" {
  security_group_id = aws_security_group.mi-sg-instancias-terraform_14.id
  ip_protocol       = "tcp"
    from_port         = 2049
    to_port           = 2049
  referenced_security_group_id = aws_security_group.mi-sg-efs-terraform_14.id
}
#Regla de salida all traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi-sg-instancias-terraform_14.id
  ip_protocol       = "-1"
    cidr_ipv4       = "0.0.0.0/0"
}

#------------------------reglas para  security group de EFS-----------
#Regla de entrada NFS
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
  security_group_id = aws_security_group.mi-sg-efs-terraform_14.id
  ip_protocol       = "tcp"
  from_port         = 2049
  to_port           = 2049
  referenced_security_group_id = aws_security_group.mi-sg-instancias-terraform_14.id
}
#Crear EFS
resource "aws_efs_file_system" "mi_efs"{
  creation_token = "mi-efs-taller-14"
  encrypted      = true

  tags = {
    Name = "mi-efs-taller-14"
  }
}

#creacion y direccionamiento de subredes
resource "aws_efs_mount_target" "mi_efs_mount_target" {
  for_each = toset([
    "subnet-06edd62fb12e53bba", # us-east-1a
    "subnet-02abfe04f7670c686", # us-east-1b
    "subnet-001f0ed92fc26a541",  # us-east-1c
    "subnet-0b9b8e78a7c772c2c",  # us-east-1d
    "subnet-0709065686d378429"  # us-east-1f
  ])
  file_system_id = aws_efs_file_system.mi_efs.id
  subnet_id      = each.value
  security_groups = [aws_security_group.mi-sg-efs-terraform_14.id]
}

# Declaracion de los recursos de AWS
resource "aws_instance" "mi_instancia_efs" {
ami                    = var.ami_id                                             #ID de la imagen de Amazon Linux
instance_type          = var.tipo_instancia                                     #Tipo de la instancia
key_name               = var.nombre_llave                                       #Nombre del archivo de par de llaves de seguridad
vpc_security_group_ids = [aws_security_group.mi-sg-instancias-terraform_14.id] # Asignar security group a la instancia
count                  = var.cantidad_instancias

user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y amazon-efs-utils
              mkdir -p /efs
              mount -t efs -o tls ${aws_efs_file_system.mi_efs.id}:/ /efs
              EOF
depends_on = [aws_efs_mount_target.mi_efs_mount_target]

tags = {
    Name = "Mi Instancia EFS - ${count.index + 1}"
    }   
}
