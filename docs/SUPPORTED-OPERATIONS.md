# Supported operations

What the landing zone does, how changes flow, and which steps are manual.

## Stages

| Stage | Path | What it manages | Applied by CI |
|---|---|---|---|
| 0 Bootstrap | `0-bootstrap/` | Seed project, state bucket, CI folder and project, Workload Identity Federation for GitHub, Terraform service accounts | Yes (push to `main`) |
| 1 Org | `1-org/envs/shared/` | Folders, organization policies, shared network hub projects, DNS hub project, logging project, SCC, tags, essential contacts | Yes |
| 3 Networks | `3-networks/envs/shared/` | Shared stage only. No resources (the DNS hub is empty) | Yes |
| 4 Projects | `4-projects/products/{spossolutions,aydam_ai}/shared/` | Product shared stages. No resources yet | Yes |
| 5 IAM | `5-iam/` | Organization IAM from `iam_config.yaml`. Empty until real groups exist | Yes |

Removed on purpose: dev, nonprod, and prod environment stages; the org KMS project; NAT, interconnect, VPN, and per-project budgets; the org log export pipeline.

## How changes flow

1. Open a PR against `main`. CI runs `fmt`, `validate`, plan, and the OPA gate for each stage. Plans only; nothing is applied.
2. Merge to `main`. CI plans again and applies the stage. Applies need write roles on the CI service account.
3. Each stage's workflow only runs when its paths change.

Gate: each Terraform job runs only when the repository variable `TF_STATE_READY` is `true`. Set it to `false` to skip all Terraform jobs.

The OPA gate runs `opa check` on the policy library and fails on any `deny` result. Deny rules: service account keys, default networks on projects, public buckets, world-open ingress.

## Operations you can run

- Add a stage resource or change a value, then open a PR. The plan shows the effect.
- Change the cost cap, labels, or org policy values in the stage's config, and merge.
- Add an IAM binding to `5-iam/iam_config.yaml` for a real group, then merge.
- Add a product stage under `4-projects/products/<name>/shared/` by copying an existing one.

## Manual steps (not automated)

- **Cloud Identity groups.** Groups `gcp-organization-admins` and `gcp-billing-admins` were created by hand in the Admin console. Membership is managed there.
- **Budget.** The `spos-finops-alerts` budget ($25, alerts at 50/80/100%) was created in the console. Google rejected budget creation through Terraform for this billing account.
- **Gmail API for the aydam sender.** Consent screens and OAuth clients are created in the console. Domain-wide delegation is not available on consumer Gmail, so sign-in and token setup are manual.
- **Secret Manager values.** Secrets are created and filled in the console.
- **Customer link.** The `spos-solutions` organization is not attached to a Cloud Identity customer. Attaching it needs a Google support case.

## Known limits

- The CI service account has read roles only. Applies that need writes will fail until write roles are granted.
- Terraform state for the old stages sits under `terraform/` in the state bucket, encrypted with a destroyed KMS key version. It is unused and cannot be deleted from here.
- The OPA library defines deny rules, but the policies under `policy-library/policies` (Config Validator YAML) are not evaluated by the gate.
- Gmail alias creation through the API is blocked for consumer accounts. Aliases must be added in the Gmail UI.
- The repo's Dependabot security updater reports errors on its own runs. This is GitHub-side and not caused by the code.
