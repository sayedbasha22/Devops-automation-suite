resource "aws_vpc" "jenkins_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { 
    Name = "jenkins-vpc" 
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.jenkins_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "ap-south-1a"
  tags = { 
    Name = "jenkins-public" 
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.jenkins_vpc.id
  tags = { 
    Name = "jenkins-igw" 
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.jenkins_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { 
    Name = "jenkins-public-rt" 
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "jenkins_sg" {
  vpc_id      = aws_vpc.jenkins_vpc.id
  name_prefix = "jenkins-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { 
    Name = "jenkins-sg" 
  }
}

resource "aws_iam_role" "jenkins_role" {
  name = "jenkins-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "admin" {
  role       = aws_iam_role.jenkins_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_instance_profile" "jenkins_profile" {
  name = "jenkins-profile"
  role = aws_iam_role.jenkins_role.name
}

resource "aws_instance" "jenkins" {
  ami                    = "ami-07a00cf47dbbc844c"  # Ubuntu 24.04 LTS
  instance_type          = "t3.medium"
  key_name               = "jenkins-key"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.jenkins_profile.name

  user_data = <<-EOF
#!/bin/bash
set -e

# Log all output
exec > >(tee /var/log/user-data.log)
exec 2> >(tee -a /var/log/user-data.log)

echo "=== Starting Jenkins installation ==="

# Update system
apt-get update -y
apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"

# Install Java 21 (REQUIRED for Jenkins 2026)
apt-get install -y openjdk-21-jdk-headless curl gnupg2 software-properties-common

# Add Jenkins repository (2026 official method)
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | gpg --dearmor -o /usr/share/keyrings/jenkins-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.gpg] https://pkg.jenkins.io/debian-stable binary/" | tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# Install Jenkins
apt-get update -y
apt-get install -y jenkins

# Fix permissions
chown -R jenkins:jenkins /var/lib/jenkins /var/cache/jenkins /var/log/jenkins

# Start Jenkins service
systemctl daemon-reload
systemctl enable jenkins
systemctl start jenkins

# Wait for startup and get password
for i in {1..60}; do
  if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
    break
  fi
  echo "Waiting for Jenkins startup... $i/60"
  sleep 5
done

# Extract password
cat /var/lib/jenkins/secrets/initialAdminPassword > /home/ubuntu/jenkins-password.txt
chown ubuntu:ubuntu /home/ubuntu/jenkins-password.txt

# Configure UFW
ufw allow 22
ufw allow 8080
ufw --force enable

echo "=== Jenkins Installation Complete ==="
echo "Jenkins URL: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ip):8080"
echo "Password: $(cat /home/ubuntu/jenkins-password.txt)"
echo "User data log: /var/log/user-data.log"
  EOF

  tags = {
    Name = "Jenkins-Master"
  }

  depends_on = [
    aws_iam_role_policy_attachment.admin
  ]
}

output "jenkins_public_ip" {
  value       = aws_instance.jenkins.public_ip
  description = "Jenkins public IP address"
}

output "jenkins_url" {
  value       = "http://${aws_instance.jenkins.public_ip}:8080"
  description = "Jenkins web interface URL"
}

output "ssh_command" {
  value       = "ssh -i jenkins-key ubuntu@${aws_instance.jenkins.public_ip}"
  description = "SSH command to connect to Jenkins server"
}

output "jenkins_password_command" {
  value       = "ssh -i jenkins-key ubuntu@${aws_instance.jenkins.public_ip} 'cat ~/jenkins-password.txt'"
  description = "Command to get Jenkins initial password"
}
