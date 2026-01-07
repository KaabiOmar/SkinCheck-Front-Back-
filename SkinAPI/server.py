from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
import io, torch, numpy as np
import torchvision.transforms as T

# ----- FastAPI app -----
app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],    # à restreindre en prod
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ----- Modèle -----
IMG_SIZE = 224
MODEL_PATH = "model_fold0_tf_efficientnet_b0_ns.pt"

device = torch.device("cpu")  # ou "cuda" si tu as un GPU sur cette machine
model = torch.jit.load(MODEL_PATH, map_location=device).eval()

# ----- Transforms d'inférence (équivalent simple à ce qu'on faisait dans Colab) -----
# Albumentations.Normalize par défaut ~ stats ImageNet, donc on reprend les mêmes :
mean = [0.485, 0.456, 0.406]
std  = [0.229, 0.224, 0.225]

infer_tfms = T.Compose([
    T.Resize(IMG_SIZE),
    T.CenterCrop(IMG_SIZE),
    T.ToTensor(),
    T.Normalize(mean=mean, std=std),
])

def to_triage(prob: float) -> str:
    """Mapping simple en 3 niveaux; à ajuster si besoin."""
    if prob < 0.33:
        return "benign"
    elif prob < 0.66:
        return "monitor"
    return "consult"

@app.post("/analyze")
async def analyze(file: UploadFile = File(...)):
    # 1) Lire l'image brute
    image_bytes = await file.read()
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")

    # 2) Prétraitement
    tensor = infer_tfms(image).unsqueeze(0).to(device)  # [1,3,H,W]

    # 3) Prédiction
    with torch.no_grad():
        logit = model(tensor)
        prob = torch.sigmoid(logit).item()

    triage = to_triage(prob)

    if triage == "benign":
        advice = "Probablement bénin. Surveillez et consultez si ça évolue."
    elif triage == "monitor":
        advice = "Surveillez et refaites une photo dans quelques jours."
    else:
        advice = "Risque détecté. Consultez un professionnel de santé."

    return {
        "label": triage,
        "confidence": float(prob),
        "advice": advice,
    }
