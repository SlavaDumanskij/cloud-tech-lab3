set -euo pipefail
docker build -f dockerfile.bad -t notes-bad:local .
trivy image --severity HIGH,CRITICAL --exit-code 0 notes-bad:local || true
docker build -f Dockerfile -t notes-good:local .
trivy image --severity HIGH,CRITICAL --exit-code 1 --ignore-unfixed notes-good:local
