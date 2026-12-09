provider "aws" {
  region = var.region
}

//Crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2-17"              
  description = "Security group para mi instancia de Terraform" 
  vpc_id      = var.vpc_id                                      
}

//Crear el security group ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb-17"                   
  description = "Security group para mi load balancer de Terraform" 
  vpc_id      = var.vpc_id                                          
}

# Reglas SG Instancias EC2
# Entrada HTTP (puerto 80) únicamente para ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
} 

# Entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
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

resource "aws_instance" "mi_instancia_ec2_elb" {
  ami                    = var.ami_id         # AMI de Amazon Linux 2023
  instance_type          = var.tipo_instancia # t2.medium
  key_name               = var.nombre_llave   # mi-par-claves-elb
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  count                  = var.cantidad_instancias

  user_data = <<-EOF
      #!/bin/bash
      #Actualizar paquetes
      dnf update -y
      #Instalar apache
      dnf install -y httpd
      #inicializar y habilitar apache
      systemctl enable --now httpd
      #Declarar las variables
      IP=$(hostname -I)
      USUARIO=$(whoami)
      HOSTNAME=$(hostname)
      FECHA=$(date)
      #Construir la pagina HTML
      cat > /var/www/html/index.html <<EOF
      <!DOCTYPE html>
      <html lang="es">
      <head>
      <meta charset="UTF-8">
      <title>Mi primera instancia por Dennis Trujillo</title>
      </head>
      <body>
      <h1>IP: $IP</h1>
      <h1>Usuario: $USUARIO</h1>
      <h1>Hostname: $HOSTNAME</h1>
      <h1>Fecha: $FECHA</h1>
      </body>
      </html>
    EOF

  tags = {
    Name = "Mi Instancia ELB - ${count.index + 1}"
  }
}
#crear el ALB
resource "aws_alb" "mi-alb-yf" {
  name               = "mi-alb-terraform-yf"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = var.subnets_id
  tags = {
    Name = "mi-alb-terraform-yf"
  }
}

#crear el target group
resource "aws_alb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terrraform-yf"
  port                          = 80
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance"
  vpc_id                        = var.vpc_id
  load_balancing_algorithm_type = "round_robin"
  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
  tags = {
    Name = "mi-target-group-terraform-yf"
  }
}

#asociar las instancias EC2 al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  target_group_arn = aws_alb_target_group.mi-target-group.arn
  target_id        = aws_instance.mi_instancia_ec2_elb[count.index].id
  port             = 80
  count            = var.cantidad_instancias
}

#creacion del listener
resource "aws_lb_listener" "mi-listener" {
  load_balancer_arn = aws_alb.mi-alb-yf.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_alb_target_group.mi-target-group.arn
  }
}
