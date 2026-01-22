#!/usr/bin/env bash
set -euo pipefail

ENV="${ENV:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/infra/envs/${ENV}"
TFVARS_FILE="${TF_DIR}/terraform.tfvars"

if [[ ! -f "${TFVARS_FILE}" ]]; then
  printf "Missing %s. Copy terraform.tfvars.example to terraform.tfvars and update placeholders.\n" "${TFVARS_FILE}" >&2
  exit 1
fi

printf "Type 'DESTROY-%s' to continue: " "${ENV}"
read -r confirm_destroy
if [[ "${confirm_destroy}" != "DESTROY-${ENV}" ]]; then
  printf "Confirmation did not match DESTROY-%s.\n" "${ENV}" >&2
  exit 1
fi

terraform -chdir="${TF_DIR}" destroy -var-file="${TFVARS_FILE}"

printf "Destroyed Terraform in %s (ENV=%s)\n" "${TF_DIR}" "${ENV}"
