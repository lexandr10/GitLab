import torch
from torchvision.models import mobilenet_v2, MobileNet_V2_Weights


def main():
    weights = MobileNet_V2_Weights.DEFAULT
    model = mobilenet_v2(weights=weights)
    model.eval()

    # Створюємо фіктивний вхід (1,3,224,224)
    example = torch.randn(1, 3, 224, 224)

    # Використаємо trace — достатньо для inference
    traced = torch.jit.trace(model, example)
    traced.save("model.pt")
    print("Saved TorchScript model to model.pt")


if __name__ == "__main__":
    main()
