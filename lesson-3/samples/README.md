# Samples Directory

Ця папка призначена для тестових зображень.

Для тестування inference.py:

1. Додайте зображення у форматі JPG, PNG або іншому форматі, який підтримує PIL
2. Запустіть: `python inference.py --image samples/your_image.jpg --topk 3`

Приклад:

```bash
python inference.py --image samples/cat.jpg --topk 5
```
