#!/usr/bin/env bash
set -euo pipefail

RG="rg_terminus_dev_sfn"
SUBSCRIPTION="1b294764-b0b2-4fec-accb-edaffa2cebcb"
VNET="vnet-terminus-dev-sfn"
KV="kv-1b294764-dev-sfn"
STORAGE="stterminusdevsfn"
ACR="crterminusdevsfn"

fail() { echo "FAIL: $1" >&2; exit 1; }

# ── 1. VNet exists ──────────────────────────────────────────────
az network vnet show -g "$RG" -n "$VNET" --subscription "$SUBSCRIPTION" -o none \
  || fail "vnet $VNET missing"

# ── 2. All five subnets exist with exact CIDRs ───────────────────
declare -A CIDRS=(
  ["snet-appgw"]="10.10.0.0/24"
  ["snet-private-endpoints"]="10.10.1.0/24"
  ["AzureBastionSubnet"]="10.10.2.0/26"
  ["snet-ops"]="10.10.3.0/27"
  ["snet-aks"]="10.10.4.0/22"
)

for s in "${!CIDRS[@]}"; do
  got=$(az network vnet subnet show -g "$RG" --vnet-name "$VNET" -n "$s" \
        --query "addressPrefix" -o tsv --subscription "$SUBSCRIPTION") \
    || fail "subnet $s missing"
  [ "$got" = "${CIDRS[$s]}" ] || fail "subnet $s CIDR=$got expected=${CIDRS[$s]}"
done

# ── 3. NAT gateway: exactly snet-aks + snet-ops ─────────────────
for s in snet-appgw snet-private-endpoints AzureBastionSubnet snet-ops snet-aks; do
  nat=$(az network vnet subnet show -g "$RG" --vnet-name "$VNET" -n "$s" \
        --query "natGateway.id" -o tsv --subscription "$SUBSCRIPTION")
  case "$s" in
    snet-aks|snet-ops)
      [ -n "$nat" ] || fail "$s missing nat gateway association" ;;
    *)
      [ -z "$nat" ] || fail "$s must NOT have nat gateway (got $nat)" ;;
  esac
done

# ── 4. Public network access disabled on KV, storage, ACR ────────
kv_pna=$(az keyvault show -n "$KV" --subscription "$SUBSCRIPTION" \
         --query "properties.publicNetworkAccess" -o tsv)
[ "$kv_pna" = "Disabled" ] || fail "key vault publicNetworkAccess=$kv_pna"

st_pna=$(az storage account show -n "$STORAGE" -g "$RG" --subscription "$SUBSCRIPTION" \
         --query "publicNetworkAccess" -o tsv)
[ "$st_pna" = "Disabled" ] || fail "storage publicNetworkAccess=$st_pna"

acr_pna=$(az acr show -n "$ACR" -g "$RG" --subscription "$SUBSCRIPTION" \
          --query "publicNetworkAccess" -o tsv)
[ "$acr_pna" = "Disabled" ] || fail "acr publicNetworkAccess=$acr_pna"

# ── 5. ACR admin user off, Key Vault RBAC on ────────────────────
acr_admin=$(az acr show -n "$ACR" -g "$RG" --subscription "$SUBSCRIPTION" \
            --query "adminUserEnabled" -o tsv)
[ "$acr_admin" = "false" ] || fail "acr adminUserEnabled=$acr_admin"

kv_rbac=$(az keyvault show -n "$KV" --subscription "$SUBSCRIPTION" \
          --query "properties.enableRbacAuthorization" -o tsv)
[ "$kv_rbac" = "true" ] || fail "key vault rbacAuthorization=$kv_rbac"

# ── 6. Every resource in the RG carries all five tags ───────────
missing=$(az resource list -g "$RG" --subscription "$SUBSCRIPTION" \
  --query "[? !(tags.Environment == 'dev'
      && tags.Project == 'terminus'
      && tags.Owner == 'chigirlat'
      && tags.ManagedBy == 'terraform'
      && tags.Location == 'southafricanorth')].name" \
  -o tsv)

[ -z "$missing" ] || fail "resources missing required tags: $missing"

echo "SMOKE TEST PASSED"