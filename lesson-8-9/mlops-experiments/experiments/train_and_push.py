import mlflow
import mlflow.sklearn
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, log_loss
import requests
import time
import os

PUSHGATEWAY_URL = (
    "http://pushgateway.monitoring.svc.cluster.local:9091/metrics/job/mlflow_experiment"
)

X, y = load_iris(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

learning_rates = [0.01, 0.1, 1.0]
epochs_list = [50, 100]

best_acc = 0
best_run_id = None

for lr in learning_rates:
    for epochs in epochs_list:
        with mlflow.start_run() as run:
            model = LogisticRegression(max_iter=epochs, C=lr)
            model.fit(X_train, y_train)

            preds = model.predict(X_test)
            proba = model.predict_proba(X_test)

            acc = accuracy_score(y_test, preds)
            loss = log_loss(y_test, proba)

            mlflow.log_param("learning_rate", lr)
            mlflow.log_param("epochs", epochs)
            mlflow.log_metric("accuracy", acc)
            mlflow.log_metric("loss", loss)

            mlflow.sklearn.log_model(model, "model")

            payload = f'mlflow_accuracy{{run_id="{run.info.run_id}"}} {acc}\n'
            payload += f'mlflow_loss{{run_id="{run.info.run_id}"}} {loss}\n'
            requests.post(PUSHGATEWAY_URL, data=payload)

            if acc > best_acc:
                best_acc = acc
                best_run_id = run.info.run_id

print("Best Run:", best_run_id, "Accuracy:", best_acc)
os.makedirs("../best_model", exist_ok=True)
local_path = mlflow.artifacts.download_artifacts(
    run_id=best_run_id, artifact_path="model"
)
os.system(f"cp -r {local_path} ../best_model/")
print("Best model saved to best_model/")
