# depends_on makes sure the storage is reachable before ECS tries to mount it
output "file_system_id" {
  value      = aws_efs_file_system.this.id
  depends_on = [aws_efs_mount_target.this]
}

output "config_access_point_id" {
  value = aws_efs_access_point.this["config"].id
}

output "files_access_point_id" {
  value = aws_efs_access_point.this["files"].id
}