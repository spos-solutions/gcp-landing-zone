package validator.gcp.lib

import rego.v1

test_deny_service_account_key if {
	count(deny) == 1 with input as {"resource_changes": [{"address": "google_service_account_key.k", "type": "google_service_account_key", "change": {"actions": ["create"], "after": {}}}]}
}

test_deny_auto_network if {
	count(deny) == 1 with input as {"resource_changes": [{"address": "google_project.p", "type": "google_project", "change": {"actions": ["update"], "after": {"auto_create_network": true}}}]}
}

test_allow_clean_project if {
	count(deny) == 0 with input as {"resource_changes": [{"address": "google_project.p", "type": "google_project", "change": {"actions": ["update"], "after": {"auto_create_network": false}}}]}
}

test_deny_public_bucket if {
	count(deny) == 1 with input as {"resource_changes": [{"address": "google_storage_bucket.b", "type": "google_storage_bucket", "change": {"actions": ["create"], "after": {"public_access_prevention": "inherited"}}}]}
}

test_deny_open_ingress if {
	count(deny) == 1 with input as {"resource_changes": [{"address": "google_compute_firewall.f", "type": "google_compute_firewall", "change": {"actions": ["create"], "after": {"direction": "INGRESS", "source_ranges": ["0.0.0.0/0"]}}}]}
}

test_no_changes_no_denies if {
	count(deny) == 0 with input as {"resource_changes": [{"address": "google_folder.f", "type": "google_folder", "change": {"actions": ["no-op"], "after": {}}}]}
}
