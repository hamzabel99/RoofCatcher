variable "name" {
    description ="Name of the ECR repository"
    type= string
  
}
variable "scan_on_push" {
    description ="Bool for scan on push of container in ecr registry"
    type= bool
  
}