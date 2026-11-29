resource "aws_efs_file_system" "this" {
  creation_token = "${var.name}-efs"
  encrypted      = true

  tags = {
    Name = "${var.name}-efs"
  }
}

resource "aws_efs_mount_target" "this" {
  count           = length(var.subnet_ids)
  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = var.subnet_ids[count.index]
  security_groups = var.security_group_ids
}

# One access point per folder, always acting as www-data (uid/gid 33)
resource "aws_efs_access_point" "this" {
  for_each       = toset(["config", "files"])
  file_system_id = aws_efs_file_system.this.id

  posix_user {
    uid = 33
    gid = 33
  }

  root_directory {
    path = "/${each.key}"
    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "0755"
    }
  }
}