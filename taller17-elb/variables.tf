#Region donde se desplegaran los recursos
variable "region" {
  description = "The AWS region"
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Id de la AMI"
  type        = string
  default     = "ami-0c230065b91270bc6"
}

variable "tipo_instancia" {
  description = "Tipo de instancia"
  type        = string
  default     = "t2.medium"
}

variable "nombre_llave" {
  description = "Nombre del par de llaves"
  type        = string
  default     = "mi-par-claves-elb"
}

variable "cantidad_instancias" {
  description = "Cantidad de instancias a crear"
  type        = number
  default     = 3
}
