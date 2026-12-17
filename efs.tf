
resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "No inbound access; outbound for SSM and EFS client traffic"
  vpc_id      = aws_vpc.lab4.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-app-sg"
  })
}

resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs-sg"
  description = "Allow NFS only from the Lab 4 app security group"
  vpc_id      = aws_vpc.lab4.id

  ingress {
    description     = "NFS from app clients"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-efs-sg"
  })
}

resource "aws_efs_file_system" "shared" {
  creation_token = "${var.project_name}-shared"
  encrypted      = true

  tags = merge(local.common_tags, {
    Name   = "${var.project_name}-shared-efs"
    Backup = "daily"
  })
}

resource "aws_efs_mount_target" "app" {
  count           = 2
  file_system_id  = aws_efs_file_system.shared.id
  subnet_id       = aws_subnet.app[count.index].id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_iam_role" "ec2_ssm" {
  name = "${var.project_name}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "presigned_uploads" {
  name = "${var.project_name}-presigned-uploads"
  role = aws_iam_role.ec2_ssm.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = "${aws_s3_bucket.assets.arn}/uploads/*"
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_ssm.name
}

resource "aws_instance" "efs_client" {
  count                       = 2
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.app[count.index].id
  vpc_security_group_ids      = [aws_security_group.app.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm.name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/efs-user-data.sh", {
    file_system_id = aws_efs_file_system.shared.id
  })

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-efs-client-${count.index + 1}"
  })

  depends_on = [
    aws_efs_mount_target.app,
    aws_iam_role_policy_attachment.ssm_core,
    aws_iam_role_policy.presigned_uploads
  ]
}

resource "aws_ebs_volume" "shared_data" {
  availability_zone = data.aws_availability_zones.available.names[0]
  size              = 1
  type              = "gp3"
  encrypted         = true

  tags = merge(local.common_tags, {
    Name   = "${var.project_name}-backup-test-volume"
    Backup = "daily"
  })
}

resource "aws_volume_attachment" "shared_data" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.shared_data.id
  instance_id = aws_instance.efs_client[0].id
}
