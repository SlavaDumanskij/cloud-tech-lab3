# Lab 3 — CI/CD

## Пайплайны и разбор практик
- **Плохой (`.github/workflows/ci-bad.yml`)**: секреты и токен хардкодом, незафиксированные ветки `@main`/`@master` и `:latest`, нет кеширования и security-gate, `pytest || true`.
- **Хороший (`.github/workflows/ci-good.yml`)**: `test-and-lint` (`ruff` + `pytest` с Postgres service) -> `build-scan-push` (Buildx, GHA cache, пуш в GHCR, Trivy CLI gate) -> `deploy-and-verify` (`self-hosted` + `docker compose` + `curl`).

## Результаты проверок
- **Красный прогон / блокировка**: `CI Bad` падает на `docker/login-action@master` из-за некорректного хардкод-токена; при падающем тесте/линте `test-and-lint` блокирует сборку и деплой.
- **Trivy до/после**:

| Образ | CRITICAL | HIGH | Статус | Что чинили / примечание |
|---|---:|---:|---|---|
| `dockerfile.bad` (`python:latest`) | 0 | 1 | Baseline | `setuptools 70.3.0`, `CVE-2025-47273` (фикс в `78.1.1`) |
| `Dockerfile` (`python:3.12-slim`) | 0 | 0 | Passed | Multi-stage сборка, `slim`-база, non-root `appuser`, `--ignore-unfixed` |

- **Зелёный прогон и проверка сервиса**: `test-and-lint` и `build-scan-push` зелёные, образ опубликован в GHCR. Стадия `deploy-and-verify` в GitHub Actions требует `self-hosted` раннер; проверка деплоя и `curl` зафиксирована скриптом `verify-deploy.sh`.
