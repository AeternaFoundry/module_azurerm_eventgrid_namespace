variable "eventgrid_namespaces" {
  description = <<EOT
Map of eventgrid_namespaces, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - capacity
    - public_network_access
    - sku
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - inbound_ip_rule (block):
        - action (optional)
        - ip_mask (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - topic_spaces_configuration (block):
        - alternative_authentication_name_source (optional)
        - dynamic_routing_enrichment (optional, block):
            - key (required)
            - value (required)
        - maximum_client_sessions_per_authentication_name (optional)
        - maximum_session_expiry_in_hours (optional)
        - route_topic_id (optional)
        - static_routing_enrichment (optional, block):
            - key (required)
            - value (required)
EOT

  type = map(object({
    location              = string
    name                  = string
    resource_group_name   = string
    capacity              = optional(number)
    public_network_access = optional(string)
    sku                   = optional(string)
    tags                  = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    inbound_ip_rule = optional(list(object({
      action  = optional(string)
      ip_mask = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    topic_spaces_configuration = optional(list(object({
      alternative_authentication_name_source = optional(list(string))
      dynamic_routing_enrichment = optional(list(object({
        key   = string
        value = string
      })))
      maximum_client_sessions_per_authentication_name = optional(number)
      maximum_session_expiry_in_hours                 = optional(number)
      route_topic_id                                  = optional(string)
      static_routing_enrichment = optional(list(object({
        key   = string
        value = string
      })))
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.inbound_ip_rule == null || (length(v.inbound_ip_rule) <= 128)
      )
    ])
    error_message = "Each inbound_ip_rule list must contain at most 128 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        length(v.name) >= 3 && length(v.name) <= 50
      )
    ])
    error_message = "must be between 3 and 50 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.capacity == null || (v.capacity >= 1 && v.capacity <= 40)
      )
    ])
    error_message = "must be between 1 and 40"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.inbound_ip_rule == null || alltrue([for item in v.inbound_ip_rule : (can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", item.ip_mask)))])
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.inbound_ip_rule == null || alltrue([for item in v.inbound_ip_rule : (item.action == null || (contains(["Allow"], item.action)))])
      )
    ])
    error_message = "must be one of: \"Allow\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.public_network_access == null || (contains(["Enabled", "Disabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Enabled\", \"Disabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.sku == null || (contains(["Standard"], v.sku))
      )
    ])
    error_message = "must be one of: \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.alternative_authentication_name_source == null || (alltrue([for x in item.alternative_authentication_name_source : contains(["ClientCertificateDns", "ClientCertificateEmail", "ClientCertificateIp", "ClientCertificateSubject", "ClientCertificateUri"], x)])))])
      )
    ])
    error_message = "must be one of: \"ClientCertificateDns\", \"ClientCertificateEmail\", \"ClientCertificateIp\", \"ClientCertificateSubject\", \"ClientCertificateUri\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.maximum_client_sessions_per_authentication_name == null || (item.maximum_client_sessions_per_authentication_name >= 1 && item.maximum_client_sessions_per_authentication_name <= 100))])
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.maximum_session_expiry_in_hours == null || (item.maximum_session_expiry_in_hours >= 1 && item.maximum_session_expiry_in_hours <= 8))])
      )
    ])
    error_message = "must be between 1 and 8"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.route_topic_id == null || (can(regex("^(/[^/]+/[^/]+)+$", item.route_topic_id))))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.dynamic_routing_enrichment == null || alltrue([for item in item.dynamic_routing_enrichment : (length(item.key) >= 1 && length(item.key) <= 20)]))])
      )
    ])
    error_message = "must be between 1 and 20 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.dynamic_routing_enrichment == null || alltrue([for item in item.dynamic_routing_enrichment : (length(item.value) >= 1 && length(item.value) <= 128)]))])
      )
    ])
    error_message = "must be between 1 and 128 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.static_routing_enrichment == null || alltrue([for item in item.static_routing_enrichment : (length(item.key) >= 1 && length(item.key) <= 20)]))])
      )
    ])
    error_message = "must be between 1 and 20 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.topic_spaces_configuration == null || alltrue([for item in v.topic_spaces_configuration : (item.static_routing_enrichment == null || alltrue([for item in item.static_routing_enrichment : (length(item.value) >= 1 && length(item.value) <= 128)]))])
      )
    ])
    error_message = "must be between 1 and 128 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_namespaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

