# AIOps Quality Project


## Опис
FastAPI сервіс із детектором дрейфу, Prometheus‑метриками, Helm‑чартом і GitOps‑деплоєм через ArgoCD. CI в GitLab робить retrain → build → push → bump Helm chart.


## Локальний запуск
```bash
python -m venv .venv && . .venv/Scripts/activate # Windows
pip install -r requirements.txt
python model/train.py
uvicorn app.main:app --reload
# POST /predict {"data": [5.1,3.5,1.4,0.2]}
```

## Helm deploy (кластер)
```
helm upgrade --install aiops ./helm -n application --create-namespace \
--set image.repository=registry.example.com/aiops/quality-service \
--set image.tag=latest 
```

## ArgoCD
- Застосунок у argocd/application.yaml із auto‑sync. Перевіряючий замінює repoURL на свій репозиторій.

## Моніторинг
- /metrics — автоматично експонується (prometheus_fastapi_instrumentator)
- Дашборд Grafana у grafana/dashboards.json (показує rate запитів, P95 latency і кількість спрацювань дрейф‑детектора app_drift_events_total).

## Логи
- Stdout сервісу збирається Promtail (дефолтна конфігурація DaemonSet). Додатково є аннотації для Service/Pod.

## GitLab CI
- Job retrain-model запускається вручну/за розкладом/на push
- Кроки: retrain → build → push → bump image.tag у Helm → commit
- Необхідні змінні: CI_REGISTRY_USER, CI_REGISTRY_PASSWORD (та Container Registry у проекті)
