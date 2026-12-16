variable "service_fabric_managed_clusters" {
  description = <<EOT
Map of service_fabric_managed_clusters, attributes below
Required:
    - client_connection_port
    - http_gateway_port
    - location
    - name
    - resource_group_name
    - lb_rule (block):
        - backend_port (required)
        - frontend_port (required)
        - probe_protocol (required)
        - probe_request_path (optional)
        - protocol (required)
Optional:
    - backup_service_enabled
    - dns_name
    - dns_service_enabled
    - password
    - password_key_vault_id (with password_key_vault_secret_name, reads password from Key Vault instead)
    - password_key_vault_secret_name (with password_key_vault_id, reads password from Key Vault instead)
    - sku
    - subnet_id
    - tags
    - upgrade_wave
    - username
    - authentication (block):
        - active_directory (optional, block):
            - client_application_id (required)
            - cluster_application_id (required)
            - tenant_id (required)
        - certificate (optional, block):
            - common_name (optional)
            - thumbprint (required)
            - type (required)
    - custom_fabric_setting (block):
        - parameter (required)
        - section (required)
        - value (required)
    - node_type (block):
        - application_port_range (required)
        - capacities (optional)
        - data_disk_size_gb (required)
        - data_disk_type (optional)
        - ephemeral_port_range (required)
        - multiple_placement_groups_enabled (optional)
        - name (required)
        - placement_properties (optional)
        - primary (optional)
        - stateless (optional)
        - vm_image_offer (required)
        - vm_image_publisher (required)
        - vm_image_sku (required)
        - vm_image_version (required)
        - vm_instance_count (required)
        - vm_secrets (optional, block):
            - certificates (required, block):
                - store (required)
                - url (required)
            - vault_id (required)
        - vm_size (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    client_connection_port         = number
    http_gateway_port              = number
    location                       = string
    name                           = string
    resource_group_name            = string
    backup_service_enabled         = optional(bool)
    dns_name                       = optional(string)
    dns_service_enabled            = optional(bool)
    password                       = optional(string)
    password_key_vault_id          = optional(string)
    password_key_vault_secret_name = optional(string)
    sku                            = optional(string)
    subnet_id                      = optional(string)
    tags                           = optional(map(string))
    upgrade_wave                   = optional(string)
    username                       = optional(string)
    lb_rule = list(object({
      backend_port       = number
      frontend_port      = number
      probe_protocol     = string
      probe_request_path = optional(string)
      protocol           = string
    }))
    authentication = optional(object({
      active_directory = optional(object({
        client_application_id  = string
        cluster_application_id = string
        tenant_id              = string
      }))
      certificate = optional(list(object({
        common_name = optional(string)
        thumbprint  = string
        type        = string
      })))
    }))
    custom_fabric_setting = optional(list(object({
      parameter = string
      section   = string
      value     = string
    })))
    node_type = optional(list(object({
      application_port_range            = string
      capacities                        = optional(map(string))
      data_disk_size_gb                 = number
      data_disk_type                    = optional(string)
      ephemeral_port_range              = string
      multiple_placement_groups_enabled = optional(bool)
      name                              = string
      placement_properties              = optional(map(string))
      primary                           = optional(bool)
      stateless                         = optional(bool)
      vm_image_offer                    = string
      vm_image_publisher                = string
      vm_image_sku                      = string
      vm_image_version                  = string
      vm_instance_count                 = number
      vm_secrets = optional(list(object({
        certificates = list(object({
          store = string
          url   = string
        }))
        vault_id = string
      })))
      vm_size = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        length(v.lb_rule) >= 1
      )
    ])
    error_message = "Each lb_rule list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.node_type == null || alltrue([for item in v.node_type : (item.vm_secrets == null || alltrue([for item in item.vm_secrets : (length(item.certificates) >= 1)]))])
      )
    ])
    error_message = "Each certificates list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        (v.password_key_vault_id == null) == (v.password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both password_key_vault_id and password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.dns_name == null || (can(regex("^[a-z0-9]+(-*[a-z0-9])*$", v.dns_name)))
      )
    ])
    error_message = "The dns name of the cluster must have lowercase letters, numbers and hyphens. The first character must be a letter and the last character a letter or number"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        (length(v.name) >= 4 && length(v.name) <= 23) && (can(regex("^[a-z0-9]+(-*[a-z0-9])*$", v.name)))
      )
    ])
    error_message = "all of: must be between 4 and 23 characters; The name of the cluster must have lowercase letters, numbers and hyphens. The first character must be a letter and the last character a letter or number"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.username == null || ((length(v.username) >= 1 && length(v.username) <= 15) && (can(regex("^[^\\\\/\"\\[\\]:|<>+=;,?*$]{1,14}$", v.username))))
      )
    ])
    error_message = "all of: must be between 1 and 15 characters; User names cannot contain special characters \\/\"\"[]:|<>+=;,$?*@"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.password == null || ((length(v.password) >= 8 && length(v.password) <= 123) && (length(trimspace(v.password)) > 0))
      )
    ])
    error_message = "all of: must be between 8 and 123 characters; must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.node_type == null || alltrue([for item in v.node_type : (item.vm_instance_count >= 3 && item.vm_instance_count <= 100)])
      )
    ])
    error_message = "must be between 3 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.node_type == null || alltrue([for item in v.node_type : (item.data_disk_type == null || (contains(["Premium_LRS", "Standard_LRS", "StandardSSD_LRS"], item.data_disk_type)))])
      )
    ])
    error_message = "must be one of: \"Premium_LRS\", \"Standard_LRS\", \"StandardSSD_LRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.active_directory == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.authentication.active_directory.client_application_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.active_directory == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.authentication.active_directory.cluster_application_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.active_directory == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.authentication.active_directory.tenant_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.certificate == null || alltrue([for item in v.authentication.certificate : (item.common_name == null || (length(trimspace(item.common_name)) > 0))]))
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.certificate == null || alltrue([for item in v.authentication.certificate : (length(trimspace(item.thumbprint)) > 0)]))
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.authentication == null || (v.authentication.certificate == null || alltrue([for item in v.authentication.certificate : (contains(["AdminClient", "ReadOnlyClient"], item.type))]))
      )
    ])
    error_message = "must be one of: \"AdminClient\", \"ReadOnlyClient\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.custom_fabric_setting == null || alltrue([for item in v.custom_fabric_setting : (length(trimspace(item.parameter)) > 0)])
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.custom_fabric_setting == null || alltrue([for item in v.custom_fabric_setting : (length(trimspace(item.section)) > 0)])
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.custom_fabric_setting == null || alltrue([for item in v.custom_fabric_setting : (length(trimspace(item.value)) > 0)])
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.client_connection_port >= 1500 && v.client_connection_port <= 65535
      )
    ])
    error_message = "must be between 1500 and 65535"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.http_gateway_port >= 1500 && v.http_gateway_port <= 65535
      )
    ])
    error_message = "must be between 1500 and 65535"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        alltrue([for item in v.lb_rule : (item.backend_port >= 1 && item.backend_port <= 65535)])
      )
    ])
    error_message = "must be between 1 and 65535"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        alltrue([for item in v.lb_rule : (item.frontend_port >= 1 && item.frontend_port <= 65535)])
      )
    ])
    error_message = "must be between 1 and 65535"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        alltrue([for item in v.lb_rule : (contains(["http", "https", "tcp"], item.probe_protocol))])
      )
    ])
    error_message = "must be one of: \"http\", \"https\", \"tcp\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        alltrue([for item in v.lb_rule : (item.probe_request_path == null || (length(trimspace(item.probe_request_path)) > 0))])
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        alltrue([for item in v.lb_rule : (contains(["tcp", "udp"], item.protocol))])
      )
    ])
    error_message = "must be one of: \"tcp\", \"udp\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.sku == null || (contains(["Basic", "Standard"], v.sku))
      )
    ])
    error_message = "must be one of: \"Basic\", \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.service_fabric_managed_clusters : (
        v.upgrade_wave == null || (contains(["Wave1", "Wave2", "Wave0"], v.upgrade_wave))
      )
    ])
    error_message = "must be one of: \"Wave1\", \"Wave2\", \"Wave0\""
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

