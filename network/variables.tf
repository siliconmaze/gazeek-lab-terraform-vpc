variable "region" {
  description = "AWS Region."
  type        = string
  default     = "eu-west-2"
}

variable "name" {
  description = "Goes into every Name tag."
  type        = string
  default     = "demo"
}

variable "vpc_cidr" {
  description = "The VPC's address range. Every subnet's range is worked out from it."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && try(tonumber(split("/", var.vpc_cidr)[1]) <= 20, false)
    error_message = "vpc_cidr must be an IPv4 range of /20 or larger, such as 10.20.0.0/16."
  }
}

variable "az_letters" {
  description = "Availability Zones, by letter. Add new ones at the end: a letter's place in the list decides its addresses."
  type        = list(string)
  default     = ["a", "b"]

  validation {
    condition     = length(var.az_letters) >= 2 && length(distinct(var.az_letters)) == length(var.az_letters)
    error_message = "Give at least two different letters."
  }
}

variable "tiers" {
  description = "Each kind of subnet, and the number its addresses start from. 4 extra bits give 16 numbers, 0 to 15."
  type        = map(number)
  default = {
    public  = 0
    private = 12
  }
}

variable "nat" {
  description = "Outbound internet for private subnets: none (free), single (one NAT gateway) or per_az (one in each zone)."
  type        = string
  default     = "none"

  validation {
    condition     = contains(["none", "single", "per_az"], var.nat)
    error_message = "nat must be none, single or per_az."
  }
}

variable "tags" {
  description = "Tags on every resource."
  type        = map(string)
  default     = { project = "terraform-vpc-workshop" }
}
