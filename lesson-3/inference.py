import argparse
import torch
from PIL import Image
from torchvision import transforms
from torchvision.models import MobileNet_V2_Weights


def load_image(path: str):
    img = Image.open(path).convert("RGB")
    return img


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", required=True, help="Path to input image")
    parser.add_argument("--topk", type=int, default=3, help="Top-K predictions to show")
    args = parser.parse_args()

    # Завантажуємо TorchScript‑модель
    model = torch.jit.load("model.pt", map_location="cpu")
    model.eval()

    # Ті ж перетворення, що й у ваг MobileNetV2
    weights = MobileNet_V2_Weights.DEFAULT
    preprocess = weights.transforms()
    categories = weights.meta.get("categories", None)

    img = load_image(args.image)
    x = preprocess(img).unsqueeze(0)

    with torch.inference_mode():
        logits = model(x)
        probs = torch.softmax(logits, dim=1)[0]
        topk = torch.topk(probs, k=args.topk)

    for rank, (idx, prob) in enumerate(
        zip(topk.indices.tolist(), topk.values.tolist()), start=1
    ):
        label = categories[idx] if categories else str(idx)
        print(f"#{rank}: {label} — {prob:.4f}")


if __name__ == "__main__":
    main()
