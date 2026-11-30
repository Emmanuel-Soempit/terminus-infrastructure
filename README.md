# terminus-infra

Terraform infrastructure for the Terminus platform on Azure: networking (VNet, subnets, NAT Gateway), Log Analytics, Key Vault, Storage, and Azure Container Registry — all private-by-default.

## Layout

```
terminus-infra/
├── bootstrap/          # one-time state backend (storage account + container + RBAC)
├── terminus/           # root module — composes all services
│   ├── tfvars/dev.tfvars
│   └── versions.tf     # backend "azurerm" + version pins
├── modules/            # reusable modules
│   ├── resource-group/
│   ├── network/
│   ├── log-analytics/
│   ├── key-vault/
│   ├── storage/
│   └── container-registry/
└── scripts/
    └── smoke.sh        # read-only verification of the live environment
```

## Prerequisites

- **Terraform** `1.17.2` (pinned via `required_version`)
- **azurerm provider** `~> 4.81` (pinned; `.terraform.lock.hcl` committed)
- **Azure CLI** — `az login` with rights to create resources in the target subscription
- Optional (for pre-commit hooks): `pre-commit`, `tflint`, `terraform-docs`, `checkov`

## Bootstrap (once)

The state backend must exist before `terminus/` can init. `bootstrap/` is a separate
root module applied once:

```bash
cd bootstrap
terraform init
terraform apply
```

This creates `rg_terminus_tfstate`, storage account `stterminustfstate1b2947`,
container `tfstate`, and grants your user `Storage Blob Data Contributor` on it.

> Note: the state storage account has `public_network_access_enabled = true` —
> it must be reachable before the VNet/private endpoints exist. Access is still
> Azure AD-authenticated (`use_azuread_auth = true`, no access keys).

## Select a workspace

State is separated per Terraform workspace (`env:/<workspace>/terminus.tfstate`
in the `tfstate` container). A precondition fails the plan if
`var.environment` doesn't match the selected workspace.

```bash
cd terminus
terraform workspace new dev     # or: terraform workspace select dev
```

## Apply

```bash
terraform init -migrate-state   # first time only, to adopt the azurerm backend
terraform apply -var-file=tfvars/dev.tfvars
```

## Verify

```bash
../scripts/smoke.sh
```

Read-only checks via `az`: VNet + all five subnet CIDRs, NAT Gateway associated
with exactly `snet-aks`/`snet-ops`, public network access disabled on Key Vault /
storage / ACR, all required tags present, ACR admin user off, Key Vault RBAC on.
Exits non-zero on any failure.

## Destroy

```bash
terraform destroy -var-file=tfvars/dev.tfvars
```

The state backend (`bootstrap/`) is not managed by this config and survives.

## Naming convention

Names are composed in `terminus/locals.tf` from `dev.tfvars` values:

| Resource | Pattern | Example |
|---|---|---|
| Resource group | `rg_<project>_<env>_<loc_short>` | `rg_terminus_dev_sfn` |
| VNet | `<vnet_name>-<project>-<env>-<loc_short>` | `vnet-terminus-dev-sfn` |
| NAT Gateway | `<nat_name>-<project>-<env>-<loc_short>` | `nat-terminus-dev-sfn` |
| Log Analytics | `<prefix>-<project>-<env>-<loc_short>` | `log-terminus-dev-sfn` |
| Key Vault | `kv-<sub_id[:8]>-<env>-<loc_short>` | `kv-1b294764-dev-sfn` |
| Storage account | `st<project><env><loc_short>` | `stterminusdevsfn` |
| Container Registry | `cr<project><env><loc_short>` | `crterminusdevsfn` |

Rules applied: Key Vault/storage/ACR names are **globally unique** across Azure;
Key Vault ≤24 chars (alphanumeric + dashes); storage/ACR alphanumeric only,
3–24 / 5–50 chars. `location_short` (e.g. `sfn` for southafricanorth) keeps
globally-unique names short.

## tfvars

`terminus/tfvars/dev.tfvars` contains configuration only — no secrets.
Secrets belong in Key Vault, fetched at runtime via managed identity.
