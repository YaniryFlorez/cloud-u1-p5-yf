output "ids_instancias" {
  description = "IDs de las instancias creadas"
  value       = aws_instance.mi_instancia_ec2_elb[*].id
}

output "ips_publicas_instancias" {
  description = "IPs publicas de las instancias creadas"
  value       = aws_instance.mi_instancia_ec2_elb[*].public_ip
}

output "zonas_disponibilidad" {
  description = "Zonas de disponibilidad de las instancias creadas"
  value       = aws_instance.mi_instancia_ec2_elb[*].availability_zone
}