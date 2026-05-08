variable "resource_group_name" { 
    type = string 
}
variable "location" {
    type = string 
}
variable "environment" { 
    type = string 
}
variable "subnet_id" { 
    type = string 
}
variable "allowed_ip_ranges" { 
    type = list(string)
    default = [] 
}
variable "tags" { 
    type = map(string)
    default = {} 
}