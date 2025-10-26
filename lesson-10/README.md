## GitLab CI

### Приклад ручного запуску:
aws stepfunctions start-execution \
  --region eu-central-1 \
  --state-machine-arn <ARN> \
  --name "train-manual-run" \
  --input '{"source": "manual"}'

  ## 1. Лямбда-функції
- `validate.py` імітує валідацію і повертає accuracy
- `log_metrics.py` приймає accuracy та логгує його


## Розгортання інфраструктури (Terraform)

- cd terraform
- terraform init
- terraform apply

- Після цього в AWS буде створено:
- 2 Lambda-функції

- IAM ролі

- Step Function train-model-pipeline

## 3. Запуск Step Function вручну
``` 
aws stepfunctions start-execution \
--region eu-central-1 \
--state-machine-arn arn:aws:states:eu-central-1:000000000000:stateMachine:train-model-pipeline \
--name "train-manual-run" \
--input '{"source": "manual"}' 
```

## GitLab CI
- Файл .gitlab-ci.yml автоматично запускає Step Function при push.
# Необхідні змінні у GitLab CI/CD:
- AWS_ACCESS_KEY_ID
- AWS_SECRET_ACCESS_KEY
- AWS_REGION
- STEP_FUNCTION_ARN - arn:aws:states:eu-central-1:000000000000:stateMachine:train-model-pipeline
- Додаються у: GitLab → Settings → CI/CD → Variables

## 5. Приклад JSON, що передається у Step Function
``` {
"source": "gitlab-ci",
"commit": "<hash>"
}
```