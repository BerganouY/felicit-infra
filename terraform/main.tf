provider "aws" {
  region = "us-east-1" # Paris
}

# 1. Création de la paire de clés SSH
resource "tls_private_key" "pk" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "kp" {
  key_name   = "k3s-key"
  public_key = tls_private_key.pk.public_key_openssh
}

resource "local_file" "ssh_key" {
  content         = tls_private_key.pk.private_key_pem
  filename        = "../ansible/private_key.pem"
  file_permission = "0400"
}

# 2. Security Group (Pare-feu)
resource "aws_security_group" "k3s_sg" {
  name        = "k3s-sg"
  description = "Allow inbound traffic"

  ingress { # SSH
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress { # HTTP (App)
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress { # K8s API (Pour kubectl)
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress { # Sortie totale
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Instance EC2 (t3.small recommandé pour k3s + Vault)
# Si tu veux 100% gratuit (t2.micro), ça risque de planter par manque de RAM.
resource "aws_instance" "k3s_node" {
  ami           = "ami-0ecb62995f68bb549" # Ubuntu 22.04
  instance_type = "t3.small"
  key_name      = aws_key_pair.kp.key_name
  security_groups = [aws_security_group.k3s_sg.name]

  tags = {
    Name = "k3s-server"
  }
}

output "server_ip" {
  value = aws_instance.k3s_node.public_ip
}