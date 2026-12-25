#!/bin/bash
# check: does the MUR portal answer this machine? register: once, with RUNNER_TOKEN. run: default.
set -euo pipefail
cd /home/runner

STATE=/home/runner/state
CREDENTIALS=(.runner .credentials .credentials_rsaparams)

case "${1:-run}" in
  check)
    url="https://bandi.mur.gov.it/tecno.php/public/cercaJobs?jv_comp_status_id=2-3&bb_type_code=%25&azione=cerca"
    page=$(mktemp)
    status=$(curl -sS -m 60 -o "$page" -w '%{http_code}' \
      -A "PostTheDoc (+$REPOSITORY_URL)" "$url")
    if [ "$status" = 200 ] && grep -q 'class="risultato"' "$page"; then
      echo "OK: the portal answers this machine"
    else
      echo "The portal does not serve its results to this machine: HTTP $status" >&2
      exit 1
    fi
    ;;
  register)
    : "${RUNNER_TOKEN:?get one from Settings > Actions > Runners > New self-hosted runner}"
    ./config.sh --unattended --replace --url "$REPOSITORY_URL" --token "$RUNNER_TOKEN" \
      --name "$RUNNER_NAME" --labels postthedoc-daily --no-default-labels
    # Kept in a volume, so that the container can be rebuilt without registering again.
    cp -p "${CREDENTIALS[@]}" "$STATE/"
    ;;
  run)
    if [ ! -f "$STATE/.runner" ]; then
      echo "Not registered yet: see docs/DEVELOPMENT.md" >&2
      exit 1
    fi
    for file in "${CREDENTIALS[@]}"; do cp -p "$STATE/$file" .; done
    exec ./run.sh
    ;;
  *)
    echo "usage: check | register | run" >&2
    exit 2
    ;;
esac
