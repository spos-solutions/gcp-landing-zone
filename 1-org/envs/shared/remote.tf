/**
 * Copyright 2022 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

// These values are retrieved from the saved terraform state of the execution
// of step 0-bootstrap using the terraform_remote_state data source.
// These values can be overridden here if needed.
// Some values, like org_id, parent_folder, and parent, must be consistent in all steps.
locals {
  org_id                                        = "216834419690"
  parent_folder                                 = ""
  parent                                        = "organizations/216834419690"
  billing_account                               = "01394E-F95D70-21B5B2"
  default_region                                = "northamerica-northeast1"
  project_prefix                                = "prj-spos"
  folder_prefix                                 = "fldr"
  networks_step_terraform_service_account_email = "sa-terraform-net@prj-b-seed-spos.iam.gserviceaccount.com"
  org_step_terraform_service_account_email      = "sa-terraform-org@prj-b-seed-spos.iam.gserviceaccount.com"
  bootstrap_folder_name                         = "1022572547693"
  cloud_build_private_worker_pool_id            = ""
  required_groups                               = {}
  restricted_enabled                            = false
  management_enabled                            = false
  identity_enabled                              = false
}

data "terraform_remote_state" "bootstrap" {
  backend = "gcs"

  config = {
    bucket = var.remote_state_bucket
    prefix = "terraform/v2/bootstrap/state"
  }
}
