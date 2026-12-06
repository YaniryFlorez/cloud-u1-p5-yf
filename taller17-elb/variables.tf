# Región de AWS donde se desplegarán los recursos
variable "region" {
  description = "The AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "id de la AMI"
  type        = string
  default     = "ami-000d209a4fc9822c4"
}

variable "tipo_instancia" {
  description = "tipo de la instancia"
  type        = string
  default     = "t2.micro"
}

variable "nombre_llave" {
  description = "Nombre del par de llaves"
  type        = string
  default     = "mi-par-claves-elb"
}

variable "cantidad_instancias" {
  description = "Cantidad de instancias"
  type        = number
  default     = 3
}