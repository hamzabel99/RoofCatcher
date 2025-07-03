variable "bucket_name" {
  description = "Nom du bucket S3"
  type        = string
}

variable "versioning_enabled" {
  description = "Activer le versioning sur le bucket"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags à appliquer"
  type        = map(string)
  default     = {}
}

variable "key" {
  description = "Key où déposer les fichers statiques du front"
  type        = string
  default     = ""

  }
  
variable "local_static_folder" {
  description = "Chemin du dossier local contenant les fichiers frontend"
  type        = string
  default     = "./frontend_build"
}

