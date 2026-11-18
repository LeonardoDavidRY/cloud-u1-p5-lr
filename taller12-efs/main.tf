provider "aws" {
    region = var.region
}
resource "aws_security_group" "mi-sg-efs-instancias" {
  name        = "mi-security-group-terraform-efs-instancias"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0098cc45777949af0" #ID de la VPC donde se creara el security group

  #reglas de entrada para SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  #reglas de salida para HTTP
  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_security_group" "mi-sg-efs" {
  name        = "mi-security-group-terraform-efs"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0098cc45777949af0" #ID de la VPC donde se creara el security group

  #reglas de entrada para SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  #reglas de salida para HTTP
  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
#declaracion de los recursos de AWS

resource "aws_instance" "mi_instancia_efs" {
  ami           = var.ami_id #AMI de Amazon Linux 2023
  instance_type = var.tipo_instancia            #tipo de instancia
  key_name      = var.nombre_llave  #nombre del par de claves para acceder a la instancia
  #security_groups = [ aws_security_group.mi-sg-efs.name ]
  count = var.cantidad_instancias
  tags = {
    Name = "Mi Instancia EFS -${count.index +1}"
  }
  vpc_security_group_ids = [aws_security_group.mi-sg-efs-instancias.id] #asignamos el security group creado anteriormente
  
}