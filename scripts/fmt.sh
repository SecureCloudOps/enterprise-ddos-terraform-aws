#!/usr/bin/env bash
set -euo pipefail

ENV="${ENV:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${ROOT_DIR}/infra"

terraform -chdir="${INFRA_DIR}" fmt -recursive

printf "Formatted Terraform in %s (ENV=%s)\n" "${INFRA_DIR}" "${ENV}"
