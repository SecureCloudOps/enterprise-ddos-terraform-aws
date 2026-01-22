#!/usr/bin/env bash
set -euo pipefail

ENV="${ENV:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

printf "Starting secret scans for ENV=%s in %s\n" "${ENV}" "${ROOT_DIR}"

if ! command -v gitleaks >/dev/null 2>&1; then
  printf "gitleaks not found. Install it (e.g., brew install gitleaks) and rerun.\n" >&2
  exit 2
fi

gitleaks detect --source "${ROOT_DIR}" --redact --gitleaks-ignore-path "${ROOT_DIR}/.gitleaksignore"
if command -v trufflehog >/dev/null 2>&1; then
  trufflehog filesystem "${ROOT_DIR}" --no-update
elif command -v docker >/dev/null 2>&1; then
  docker run --rm -v "${ROOT_DIR}:/repo" trufflesecurity/trufflehog:latest filesystem /repo --no-update
else
  printf "trufflehog not found and docker unavailable; skipping trufflehog scan.\\n" >&2
fi

found=0

if git -C "${ROOT_DIR}" grep -nE "AKIA|ASIA" -- .; then
  printf "Potential AWS access key prefix found.\n" >&2
  found=1
fi

if git -C "${ROOT_DIR}" grep -nE "aws_secret_access_key" -- .; then
  printf "Potential AWS secret access key detected.\n" >&2
  found=1
fi

if git -C "${ROOT_DIR}" grep -nE "BEGIN RSA PRIVATE KEY|PRIVATE KEY-----" -- .; then
  printf "Potential private key material detected.\n" >&2
  found=1
fi

if [[ "${found}" -ne 0 ]]; then
  exit 1
fi

printf "Secret scans completed with no obvious findings.\n"
