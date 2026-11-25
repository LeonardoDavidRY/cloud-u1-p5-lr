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
