variable "netapp_account_lookup" {
  description = <<EOT
Map of netapp_account_lookup, attributes below
Required:
    - name
    - resource_group_name
Optional:
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - read (optional)
EOT

  type = map(object({
    name                = string
    resource_group_name = string
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      read = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        can(regex("^[-_\\da-zA-Z]{3,64}$", v.name))
      )
    ])
    error_message = "must be between 3 and 64 characters in length and contains only letters, numbers, underscore or hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_account_lookup : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: UserAssigned, SystemAssigned"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

