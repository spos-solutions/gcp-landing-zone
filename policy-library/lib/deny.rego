package validator.gcp.lib

import rego.v1

# Resource changes that will be created or updated by this plan
planned contains rc if {
	some rc in input.resource_changes
	some action in rc.change.actions
	action in {"create", "update"}
}

# Service account keys are not allowed (use Workload Identity Federation)
deny contains msg if {
	some rc in planned
	rc.type == "google_service_account_key"
	msg := sprintf("%s: service account keys are not allowed", [rc.address])
}

# Projects must not get default networks
deny contains msg if {
	some rc in planned
	rc.type == "google_project"
	rc.change.after.auto_create_network == true
	msg := sprintf("%s: auto_create_network must be false", [rc.address])
}

# Buckets must enforce public access prevention
deny contains msg if {
	some rc in planned
	rc.type == "google_storage_bucket"
	rc.change.after.public_access_prevention != "enforced"
	msg := sprintf("%s: public_access_prevention must be enforced", [rc.address])
}

# No ingress from the whole internet
deny contains msg if {
	some rc in planned
	rc.type == "google_compute_firewall"
	rc.change.after.direction == "INGRESS"
	some range in rc.change.after.source_ranges
	range == "0.0.0.0/0"
	msg := sprintf("%s: ingress from 0.0.0.0/0 is not allowed", [rc.address])
}
