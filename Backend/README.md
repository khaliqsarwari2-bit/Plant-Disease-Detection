# Plant Disease Detection — FastAPI Backend

API-only refactor of the uploaded Plant Disease Detection project. The original
39-class CNN architecture, class ordering, and CSV catalog records are retained.
The Flask app, HTML templates, and frontend routes are not part of this backend.

## 1. Requirements

- Python 3.10–3.14 (install a PyTorch wheel supported by your Python/platform)
- Original trained weights: `plant_disease_model_1_latest.pt`

**Important:** The ZIP uploaded for this task did not contain the trained
`.pt` weights file. The backend code and catalog are present, but inference
will return HTTP 503 until you copy the original weights into `weights/`.

Expected location:

```text
Plant-Disease-Detection-FastAPI/
└── weights/
    └── plant_disease_model_1_latest.pt
```

## 2. Install on Ubuntu

Run from the project root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

If the PyTorch wheel is unavailable for your Python version, use a Python
version supported by the current PyTorch release (Python 3.12 is a practical
fallback), or install PyTorch using the official selector:
https://pytorch.org/get-started/locally/

## 3. Start the API

```bash
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

Open the interactive API docs:

- Swagger UI: http://127.0.0.1:8000/docs
- OpenAPI schema: http://127.0.0.1:8000/openapi.json
- Health: http://127.0.0.1:8000/api/v1/health

## 4. Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | API welcome and endpoint links |
| GET | `/api/v1/health` | API/model readiness and device |
| POST | `/api/v1/predict` | Predict from multipart image field named `image` |
| GET | `/api/v1/diseases` | List the 39 supported classes |
| GET | `/api/v1/diseases/{disease_id}` | Get disease and catalog metadata |

### Example prediction request

```bash
curl -X POST "http://127.0.0.1:8000/api/v1/predict" \
  -H "accept: application/json" \
  -F "image=@/path/to/leaf.jpg"
```

The API accepts JPEG, PNG, and WEBP files up to 10 MB.

## 5. Flutter integration

Send the image as `multipart/form-data` to:

```text
POST http://YOUR_SERVER_IP:8000/api/v1/predict
```

The multipart field name must be `image`. For Android emulator local development,
the host machine is usually reachable at `http://10.0.2.2:8000`. For a physical
phone, use the computer's LAN IP and bind Uvicorn to `0.0.0.0` on a trusted network.

Set `CORS_ORIGINS` for browser-based clients. Native Flutter HTTP requests are
not governed by browser CORS, but still need network reachability and server
permissions.

## 6. Model behavior and limitations

- The original CNN produces 39 class logits; the API applies softmax and returns
  the winning class and its softmax score as `confidence`.
- The original image preprocessing is retained: RGB, resize to 224×224,
  channel-first float tensor in [0, 1].
- The CSV row at the predicted class index supplies the disease text and
  supplement metadata.
- A softmax score is not a calibrated probability or proof of diagnosis.
  The original project reports benchmark performance; validate on independent
  field images before real agricultural decisions.
- The supplement catalog comes from the original repository data. It is not
  an endorsement or a prescription; consult a qualified agronomist.

## Source

Original project: https://github.com/manthan89-py/Plant-Disease-Detection
