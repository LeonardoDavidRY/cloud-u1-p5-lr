provider "aws" {
  region = var.region
}
#declaracion de los recursos de AWS
resource "aws_security_group" "mi-sg-efs-instancias-14" {
  name        = "mi-security-group-terraform-efs-instancias"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0098cc45777949af0" #ID de la VPC donde se creara el security group

}
resource "aws_security_group" "mi-sg-efs-14" {
  name        = "mi-security-group-terraform-efs"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0098cc45777949af0" #ID de la VPC donde se creara el security group

}
#Reglas SG Instancias
#Entrada SSH 
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  cidr_ipv4 = "0.0.0.0/0"
}

#Salida a EFS 2049
resource "aws_vpc_security_group_egress_rule" "salida-efs" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #Destino
  referenced_security_group_id = aws_security_group.mi-sg-efs-14.id
}
  
#Salida a internet All Traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "-1"
  #Destino
  cidr_ipv4 = "0.0.0.0/0"
  
}
#Reglas SG EFS
#Entrada EFS 2049
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
  security_group_id = aws_security_group.mi-sg-efs-14.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #Origen
  referenced_security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  
}
#No se requiere reglas de salida
#Creacion EFS
resource "aws_efs_file_system" "mi_efs" {
  creation_token = "mi-efs-taller-14"
  encrypted      = true

  tags = {
    Name = "Mi-EFS-Taller-14"
  }
}
#creacion target mount - direcciones de subred
resource "aws_efs_mount_target" "efs_mount_targets" {
  for_each = toset([
    "subnet-0081a7d187d2a9706", # us-east-1a
    "subnet-015e520e9cd50f658", # us-east-1b
    "subnet-08a66796c294c7efa", # us-east-1c
    "subnet-09ccfe5ac1032ad3c", # us-east-1d
    "subnet-02da2772c451a384d"  # us-east-1f
  ])

  file_system_id  = aws_efs_file_system.mi_efs.id
  subnet_id       = each.value
  security_groups = [aws_security_group.mi-sg-efs-14.id]
}
#creacion instancias
resource "aws_instance" "mi_instancia_efs" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id         # AMI de Amazon Linux 2023
  instance_type          = var.tipo_instancia # t2.micro
  key_name               = var.nombre_llave   # mi-primera-llaves-lr
  vpc_security_group_ids = [aws_security_group.mi-sg-efs-instancias-14.id]

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y amazon-efs-utils
              mkdir -p /efs1
              mount -t efs -o tls ${aws_efs_file_system.mi_efs.id}:/ /efs1
              EOF

  depends_on = [aws_efs_mount_target.efs_mount_targets]

  tags = {
    Name = "Mi Instancia EFS - ${count.index + 1}"
  }
}
