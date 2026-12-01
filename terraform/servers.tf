# The key pair, the two firewalls, the two servers and the outputs. The network is in main.tf (provided).

# ---------- Example (done): the key pair ----------
# Key pair names are unique in the whole AWS account, which your class shares: the name carries your handle.
resource "aws_key_pair" "lab" {
  key_name   = "handoff-${local.student}"
  public_key = file(var.public_key_path)
}

# ---------- Example (done): the web server's security group ----------
resource "aws_security_group" "web" {
  name        = "handoff-web"
  description = "Pollie web server"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "handoff-web" }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0" # the web site, for everyone
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = var.my_ip_cidr # SSH from your address only
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "web_out" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # all traffic out
}

# ---------- TODO 1: the app server's security group ----------
# Like the web group above, named "handoff-app", with three rules:
#   - port 8000 ONLY from the web server's group: instead of cidr_ipv4, use
#       referenced_security_group_id = aws_security_group.web.id
#   - port 22 from var.my_ip_cidr
#   - all traffic out

# ---------- TODO 2: BOTH servers from ONE resource ----------
# A local map with two entries, role => the security group id of that role:
#   locals {
#     servers = {
#       web = aws_security_group.web.id
#       app = aws_security_group.app.id
#     }
#   }
# Then ONE aws_instance resource, named server, with  for_each = local.servers  and:
#   ami = data.aws_ssm_parameter.ubuntu.value, instance_type = "t3.micro", subnet_id = aws_subnet.public.id,
#   key_name = aws_key_pair.lab.key_name, vpc_security_group_ids = [each.value],
#   a metadata_options block with http_tokens set to "required"   (IMDSv2)
#   tags: Name = "pollie-${each.key}"  and  Role = each.key
# (each.key is "web" or "app", each.value is the group id)

# ---------- TODO 3: the outputs ----------
#   web_url  = "http://${aws_instance.server["web"].public_ip}"
#   ssh_hint = a ready ssh command:  ssh -i keys/id_ed25519 -o IdentitiesOnly=yes ubuntu@<that same IP>


resource "aws_security_group" "app" {
  name        = "handoff-app"
  description = "Pollie app server"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "handoff-app" }
}

resource "aws_vpc_security_group_ingress_rule" "app_8000" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 8000
  to_port                      = 8000
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = var.my_ip_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "app_out" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

locals {
  servers = {
    web = aws_security_group.web.id
    app = aws_security_group.app.id
  }
}

resource "aws_instance" "server" {
  for_each               = local.servers
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  key_name               = aws_key_pair.lab.key_name
  vpc_security_group_ids = [each.value]

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "pollie-${each.key}"
    Role = each.key
  }
}

output "web_url" {
  value = "http://${aws_instance.server["web"].public_ip}"
}

output "ssh_hint" {
  value = "ssh -i keys/id_ed25519 -o IdentitiesOnly=yes ubuntu@${aws_instance.server["web"].public_ip}"
}