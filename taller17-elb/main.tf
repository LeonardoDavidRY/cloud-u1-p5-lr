provider "aws" {
  region = "us-east-1"
}

//Crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"         #nombre del security group
  description = "Security group para mi instancia de Terraform" #descripcion del security group
  vpc_id      = "vpc-0098cc45777949af0"                   #ID del VPC donde se creará el security group
}

//Crear el security group ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"         #nombre del security group
  description = "Security group para mi load balancer de Terraform" #descripcion del security group
  vpc_id      = "vpc-0098cc45777949af0"                   #ID del VPC donde se creará el security group
}
#Crear las reglas de entrada y salida del security group EC2 y del elb

#Crear las tres instancias ec2 
