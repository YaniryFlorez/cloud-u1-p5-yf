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
variable "vpc_id"{
  description = "id de vpc"
  type       = string
  default    = "vpc-06c83734998c3a19a" 
}

variable "subnets_id"{
  description = "Ids de subnets"
  type        = list(string)
  default     =["subnet-0709065686d378429","subnet-0b9b8e78a7c772c2c","subnet-06edd62fb12e53bba","subnet-014602234dad1380a","subnet-001f0ed92fc26a541","subnet-02abfe04f7670c686"]
}
