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

/*
# Declaracion de los recursos de AWS
resource "aws_instance" "mi_instancia_efs" {
ami                    = var.ami_id                                             #ID de la imagen de Amazon Linux
instance_type          = var.tipo_instancia                                     #Tipo de la instancia
key_name               = var.nombre_llave                                       #Nombre del archivo de par de llaves de seguridad
vpc_security_group_ids = [aws_security_group.mi-sg-instancias-terraform_14.id] # Asignar security group a la instancia
count                  = var.cantidad_instancias
tags = {
    Name = "Mi Instancia EFS - ${count.index + 1}"
    }   
}*/
