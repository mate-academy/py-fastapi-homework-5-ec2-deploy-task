#!/usr/bin/env bash
set -euo pipefail

# Systems Manager runs this script on EC2 with the revision tested by CI.
# For a manual run, locate the checkout relative to this file.
if [[ $# -ge 2 ]]; then
    cd -- "$2"
else
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
fi

exec 9>"$(git rev-parse --git-dir)/ec2-deploy.lock"
flock 9
git fetch origin refs/heads/main
latest=$(git rev-parse FETCH_HEAD)
revision=${1:-$latest}
if [[ "$revision" != "$latest" ]]; then
    echo "The tested revision is no longer the tip of main." >&2
    exit 1
fi
if ! git diff --quiet HEAD --; then
    echo "The server checkout has uncommitted changes." >&2
    exit 1
fi

# Reclaim unused build cache before rebuilding on the small EC2 root disk.
docker buildx prune --all --force --max-used-space 2gb --min-free-space 4gb >/dev/null
free_kib=$(df --output=avail "$(docker info --format '{{.DockerRootDir}}')" | tail -n 1)
if (( free_kib < 3 * 1024 * 1024 )); then
    echo "Deployment requires at least 3 GiB free on the Docker filesystem. Available: ${free_kib} KiB." >&2
    exit 1
fi

git checkout --detach "$revision"
# SSM truncates long command output. Keep the end of the build log on failure.
compose_log=$(mktemp)
trap 'rm -f "$compose_log"' EXIT
if ! docker compose -f docker-compose-prod.yml up -d --build >"$compose_log" 2>&1; then
    tail -c 7000 "$compose_log" >&2
    exit 1
fi
curl --fail --silent --show-error --retry 45 --retry-all-errors \
    --retry-delay 2 --max-time 5 --output /dev/null \
    'http://127.0.0.1/api/v1/theater/movies/?per_page=1'
printf 'Deployed %s. The movie catalogue is responding.\n' "$revision"
