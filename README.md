# Итоговый облачный проект

Лабораторная работа № 15 по дисциплине «Основы облачных технологий». Flask-сервис `cloud-demo` возвращает JSON и служит примером сквозной проверки приложения в GitHub Actions.

Версия приложения — **1.0**. Маршрут `GET /version` возвращает `{"version":"1.0"}`.

## Схема компонентов

```mermaid
flowchart LR
  A[Коммит в GitHub] --> B[unit-tests: pytest]
  A --> C[iac-check: Terraform]
  B --> D[k8s-smoke: Docker и kind]
  C --> D
  D --> E[Service:80]
  E --> F[Две реплики Flask:8000]
```

## Локальный запуск

Из корня проекта с Python 3.12:

```shell
python -m pip install -r requirements-dev.txt
python -m pytest -q
python -m flask --app app run --port 8000
```

В другом терминале выполните `curl http://127.0.0.1:8000/health`. Ожидаемый ответ с HTTP 200:

```json
{"status":"ok"}
```

В PowerShell можно использовать `curl.exe`. Для запуска в Docker выполните `docker build -t cloud-demo:final .` и `docker run --rm -p 127.0.0.1:8000:8000 cloud-demo:final`.

## CI/CD

Workflow запускается на push, в pull request и вручную через Actions. [Открыть Final cloud project CI/CD](https://github.com/Renat343/cloud-final-project/actions/workflows/final-ci.yml).

| Job | Назначение |
| --- | --- |
| `unit-tests` | Проверяет коды HTTP и JSON маршрутов Flask через pytest. |
| `iac-check` | Проверяет формат Terraform, устанавливает провайдер по lock-файлу и валидирует конфигурацию. |
| `k8s-smoke` | После двух успешных проверок собирает образ, загружает его в kind, ждёт готовности двух реплик и проверяет HTTP 200 и JSON через Kubernetes Service. |

## Kubernetes и Terraform

- `k8s/` содержит Deployment с двумя репликами и readiness probe по `/health`. Service типа ClusterIP направляет запросы с порта 80 на порт 8000.
- `infra/` демонстрирует Terraform на ресурсе `local_file` с входной переменной, выходным значением и lock-файлом. Pipeline выполняет проверку конфигурации без `terraform apply`.
- Кластер kind существует в рамках GitHub-hosted runner. Для HTTP-проверки используется временный port-forward. Проекту не нужны облачный аккаунт, внешний реестр и секреты.

## Результаты и отчёт

В [успешном запуске версии 1.0](https://github.com/Renat343/cloud-final-project/actions/runs/48521541198) прошли три теста Flask и проверка Terraform. Kubernetes запустил две реплики, а запрос `/health` через Service вернул HTTP 200 и `{"status":"ok"}`.

В [контрольном запуске](https://github.com/Renat343/cloud-final-project/actions/runs/48521053425) ожидание HTTP 201 привело к падению `unit-tests` и пропуску `k8s-smoke`. После возврата HTTP 200 [все три задания прошли](https://github.com/Renat343/cloud-final-project/actions/runs/48521200344).

[Технический отчёт в PDF](docs/Lab-15-Cloud-CI-CD.pdf) · [История коммитов](https://github.com/Renat343/cloud-final-project/commits/main)
