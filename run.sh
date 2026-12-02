#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${DOCKER_HOST:-}" ]]; then
  export DOCKER_HOST
  DOCKER_HOST="$(docker context inspect "$(docker context show)" --format '{{.Endpoints.docker.Host}}')"
fi

if [[ "${1:-}" == "destroy" && $# -eq 1 ]]; then
  terraform -chdir="$root/infra" init
  terraform -chdir="$root/infra" destroy -auto-approve
  exit 0
fi

if [[ $# -ne 0 ]]; then
  echo "Usage: $0 [destroy]" >&2
  exit 2
fi

mkdir -p "$root/evidence"
docker build -t net2008-pa3:1.0 "$root/app"
terraform -chdir="$root/infra" init
terraform -chdir="$root/infra" apply -auto-approve 2>&1 | tee "$root/evidence/terraform_apply.txt"

app_exit="$(docker wait pa3-app)"
if [[ "$app_exit" != "0" ]]; then
  echo "pa3-app failed with exit code $app_exit" >&2
  docker logs pa3-app >&2
  exit 1
fi

student_id_last4="$(terraform -chdir="$root/infra" output -raw student_id_last4)"
report_url="$(terraform -chdir="$root/infra" output -raw report_url)"
export ANSIBLE_NOCOLOR=1
ansible-playbook -i "$root/ansible/inventory.ini" "$root/ansible/site.yml" \
  --extra-vars "{\"student_id_last4\":\"$student_id_last4\"}"
ansible-playbook -i "$root/ansible/inventory.ini" "$root/ansible/site.yml" \
  --extra-vars "{\"student_id_last4\":\"$student_id_last4\"}" 2>&1 | tee "$root/evidence/ansible_run2.txt"
if ! awk '/^pa3-report[[:space:]]*:/ && /changed=0([[:space:]]|$)/ && /unreachable=0([[:space:]]|$)/ && /failed=0([[:space:]]|$)/ { found=1 } END { exit !found }' "$root/evidence/ansible_run2.txt"; then
  echo "The second Ansible run was not idempotent." >&2
  exit 1
fi

python3 "$root/tools/check_report.py" "$report_url" 2>&1 | tee "$root/evidence/check_report.txt"
curl --fail --silent --show-error "$report_url/summary.json" -o "$root/evidence/summary.json"
echo "Report: $report_url"
