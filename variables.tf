# variables.tf
variable "agent_count" {
    description = "count of k3 worker nodes"
    type        = number
    default     = 2
}