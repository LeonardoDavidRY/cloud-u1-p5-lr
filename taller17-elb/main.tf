provider "aws" {
  region = var.region
}

//Crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2-alb"               #nombre del security group
  description = "Security group para mi instancia de Terraform" #descripcion del security group
  vpc_id      = "vpc-0098cc45777949af0"                         #ID del VPC donde se creará el security group
}

//Crear el security group ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb-alb"                   #nombre del security group
  description = "Security group para mi load balancer de Terraform" #descripcion del security group
  vpc_id      = "vpc-0098cc45777949af0"                             #ID del VPC donde se creará el security group
}

# Reglas SG Instancias EC2

# Entrada SSH desde cualquier origen
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

# Entrada HTTP (puerto 80) únicamente desde el ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_desde_elb" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

# Salida a internet All Traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}


# Reglas SG ELB

# Entrada HTTP (puerto 80) desde internet
resource "aws_vpc_security_group_ingress_rule" "entrada_http_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# Salida HTTP (puerto 80) hacia las instancias EC2
resource "aws_vpc_security_group_egress_rule" "salida_http_elb_a_ec2" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

# Creación de las tres instancias EC2

resource "aws_instance" "mi_instancia_elb" {
  count                  = var.cantidad_instancias
  ami                    = var.ami_id         # AMI de Amazon Linux 2023
  instance_type          = var.tipo_instancia # t2.medium
  key_name               = var.nombre_llave   # mi-par-claves-elb
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  user_data = <<-EOF
  #!/bin/bash
  dnf update -y
  dnf install -y httpd
  systemctl enable --now httpd
 
  # Declarar las variables
  IP=$(hostname -I)
  USUARIO=$(whoami)
  HOSTNAME=$(hostname)
  FECHA=$(date)
 
  # Pagina HTML
  cat > /var/www/html/index.html <<HTML
  <!DOCTYPE html>
  <html lang="es">
  <head>
  <meta charset="UTF-8">
  <title>Mi primera instancia EC2</title>
  </head>
  <body>
  <h1>Bienvenidos a AWS</h1>
  <h1>IP: $IP</h1>
  <h1>Usuario: $USUARIO</h1>
  <h1>Hostname: $HOSTNAME</h1>
  <h1>Fecha: $FECHA</h1>
  </body>
  </html>
  HTML
  EOF


  tags = {
    Name = "Mi Instancia ELB - ${count.index + 1}"
  }
}
#Crear el ALB
resource "aws_lb" "mi-alb" {
  name               = "mi-alb-terraform"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = ["subnet-02da2772c451a384d", "subnet-015e520e9cd50f658","subnet-02a2252a281d95b83", "subnet-09ccfe5ac1032ad3c", "subnet-08a66796c294c7efa", "subnet-0081a7d187d2a9706" ] #subnets publicas del VPC

  tags = {
    Name ="mi-alb-terraform"
  }
}

#Crear el target group
//crear el target group
resource "aws_lb_target_group" "mi-target-group" {
  name                          = "mi-target-group-terraform"
  port                          = 80 //protocolo con el que se comunicara con las instancias
  protocol                      = "HTTP"
  protocol_version              = "HTTP1"
  target_type                   = "instance" //tipo de target, puede ser instance, ip o lambda
  vpc_id                        = "vpc-0098cc45777949af0"
  load_balancing_algorithm_type = "round_robin"

  #heath checks
  health_check {
    enabled = true
    #protocol
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30 //por cada pregunta
    timeout             = 5  //tiempo de espera para que responda
    healthy_threshold   = 2  //numero de respuesta exitosas para considerar la instancia saludable
    unhealthy_threshold = 2  //numero de respuestas fallidas para considerar la instancia no saludable
    matcher = "200"
    
  }
  tags = {
    Name ="mi-target-group-terraform"
  }
}
//Asociar las instancias EC2 al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count            = 3
  #indentificador ARN del target group
  target_group_arn = aws_lb_target_group.mi-target-group.arn
  #indentificador de la instancia EC2 
  target_id        = aws_instance.mi_instancia_elb[count.index].id
  port             = 80
}
#creacion del listener del ALB 
resource "aws_lb_listener" "mi-listener" {
  #indentificador ARN del ALB
  load_balancer_arn = aws_lb.mi-alb.arn
  #puerto donde esta escuchando el listener
  port = 80
  protocol = "HTTP"
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
  
}

