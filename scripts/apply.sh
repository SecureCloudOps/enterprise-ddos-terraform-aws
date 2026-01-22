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

printf "Type '%s' to continue: " "${ENV}"
read -r confirm_env
if [[ "${confirm_env}" != "${ENV}" ]]; then
  printf "Confirmation did not match ENV=%s.\n" "${ENV}" >&2
  exit 1
fi

"${ROOT_DIR}/scripts/validate.sh"
terraform -chdir="${TF_DIR}" apply -var-file="${TFVARS_FILE}"

printf "Applied Terraform in %s (ENV=%s)\n" "${TF_DIR}" "${ENV}"
