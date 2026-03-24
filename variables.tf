variable "yc_token" {
  description = "IAM token for Yandex Cloud. Optional if YC_TOKEN is set in the environment."
  type        = string
  default     = ""
  sensitive   = true
}

variable "cloud_id" {
  description = "Yandex Cloud cloud ID. Optional if YC_CLOUD_ID is set in the environment."
  type        = string
  default     = ""
}

variable "folder_id" {
  description = "Yandex Cloud folder ID. Optional if YC_FOLDER_ID is set in the environment."
  type        = string
  default     = ""
}

variable "zone" {
  description = "Default availability zone."
  type        = string
  default     = "ru-central1-a"
}

variable "project_name" {
  description = "Prefix for resource names."
  type        = string
  default     = "yc-demo"
}

variable "environment" {
  description = "Environment label."
  type        = string
  default     = "dev"
}

variable "labels" {
  description = "Additional labels for all resources."
  type        = map(string)
  default     = {}
}

variable "image_family" {
  description = "Image family used for all VMs."
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "platform_id" {
  description = "Compute platform ID."
  type        = string
  default     = "standard-v3"
}

variable "boot_disk_type" {
  description = "Boot disk type."
  type        = string
  default     = "network-hdd"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size for all VMs in GB."
  type        = number
  default     = 10
}

variable "instance_core_fraction" {
  description = "Guaranteed vCPU fraction for all VMs."
  type        = number
  default     = 20
}

variable "preemptible" {
  description = "Use preemptible VMs to reduce demo cost."
  type        = bool
  default     = true
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.10.10.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet."
  type        = string
  default     = "10.10.20.0/24"
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to connect to the bastion host over SSH."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_http_cidrs" {
  description = "CIDR blocks allowed to connect to the web servers over HTTP."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_public_key" {
  description = "Public SSH key content that will be added to the ubuntu user."
  type        = string
}

variable "web_public_ip" {
  description = "Assign public IP addresses to web servers."
  type        = bool
  default     = true
}

variable "bastion_cores" {
  description = "vCPU count for bastion."
  type        = number
  default     = 2
}

variable "bastion_memory_gb" {
  description = "RAM for bastion in GB."
  type        = number
  default     = 2
}

variable "web_cores" {
  description = "vCPU count for each web server."
  type        = number
  default     = 2
}

variable "web_memory_gb" {
  description = "RAM for each web server in GB."
  type        = number
  default     = 2
}

variable "web_instance_names" {
  description = "Names for the web servers."
  type        = list(string)
  default     = ["web-1", "web-2"]

  validation {
    condition     = length(var.web_instance_names) == 2
    error_message = "This assignment expects exactly two web servers."
  }
}
