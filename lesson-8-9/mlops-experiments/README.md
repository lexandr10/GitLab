# Моніторинг якості моделей (MLflow + PushGateway + Grafana)

## Попередні умови

- ArgoCD встановлено
- Grafana + Prometheus розгорнуті
- Кластер EKS доступний через `kubectl`

## Запуск

```bash
cd experiments
pip install -r requirements.txt
python train_and_push.py

```

## Перевірка MLflow

kubectl -n application port-forward svc/mlflow 5000:5000

# UI → http://localhost:5000

## Перевірка PushGateway

kubectl -n monitoring port-forward svc/pushgateway 9091:9091

# UI → http://localhost:9091

## Перегляд у Grafana

- mlflow_accuracy
- mlflow_loss
