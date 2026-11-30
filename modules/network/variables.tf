variable "vnet_name" {
  type = string
}

variable "address_space" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "nat_gateway_name" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "subnets" {
  type = map(object({
    prefix      = string
    nat_gateway = optional(bool, false) # true → gets a NAT gateway
  }))
}