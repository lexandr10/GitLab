# Lesson 3 — Контейнеризація ML‑моделей


Цей проєкт демонструє:
- Bash‑скрипт для підготовки середовища DevOps/ML (`install_dev_tools.sh`).
- Експорт PyTorch‑моделі MobileNetV2 у формат TorchScript (`export_model.py`).
- Простий inference‑сервіс (`inference.py`) для отримання top‑3 класів ImageNet.
- Два Dockerfile: `Dockerfile.fat` (важкий) і `Dockerfile.slim` (multi‑stage).


## Швидкий старт


> Потрібні: Linux/macOS/WSL2. Для Windows PowerShell є команди нижче.


1) Експорт моделі у TorchScript: python3 export_model.py
2) Локальний inference (без Docker): python3 inference.py --image ./samples/cat.jpg --topk 3
3) Збірка "важкого" образу: docker build -f Dockerfile.fat -t ml-infer:fat .
4) Збірка "slim" образу (multi‑stage): docker build -f Dockerfile.slim -t ml-infer:slim .
5) Запуск у контейнері (приклад із томом для зображень):
- # Linux/macOS/WSL2
- docker run --rm -v "$(pwd)/samples:/samples:ro" ml-infer:fat \
--image /samples/cat.jpg --topk 3


- docker run --rm -v "$(pwd)/samples:/samples:ro" ml-infer:slim \
--image /samples/dog.jpg --topk 3
- # Windows PowerShell (еквівалент):
- $pwdPath = (Get-Location).Path
- docker run --rm -v "$pwdPath\samples:/samples:ro" ml-infer:fat --image /samples/cat.jpg --topk 3

## Порівняння образів для comparison.txt:
- docker image ls | grep ml-infer


- docker history ml-infer:fat


- docker history ml-infer:slim
