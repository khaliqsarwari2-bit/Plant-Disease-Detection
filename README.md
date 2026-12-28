# 🌱 Farmer — Smart Agriculture & Plant Disease Detection

**Farmer** is a smart agriculture application designed to help farmers manage agricultural activities, monitor farm information, and identify plant diseases using Artificial Intelligence.

The project combines a cross-platform Flutter application, Supabase authentication, an AI-powered agricultural chatbot, and a FastAPI backend powered by a YOLOv8 model for plant disease detection.

## ✨ Features

### 📱 Flutter Application

- **Authentication:** Email and password registration and login using Supabase.
- **Password Recovery:** Recover access to user accounts.
- **Dashboard:** Centralized agricultural management interface.
- **Farm Activities:** Manage planting and harvesting activities.
- **Statistics:** View agricultural activity statistics.
- **Plant Disease Detection:** Upload plant images and receive AI-based detection results.
- **AI Chatbot:** Interact with an AI-powered agricultural assistant.
- **Monitor:** Access farm monitoring features.
- **News:** Agricultural news interface.
- **User Profile:** View account information and manage account sessions.

### 🤖 AI & Backend

- FastAPI-based REST API.
- YOLOv8-based plant disease detection.
- Image upload and prediction endpoint.
- Disease information and metadata catalog.
- Model health and readiness monitoring.
- Integration with the Flutter application.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Supabase | Authentication and backend services |
| Python | Backend and AI development |
| FastAPI | REST API development |
| YOLOv8 | Plant disease object detection |
| PyTorch | Deep learning framework |
| OpenRouter API | AI chatbot integration |
| SharedPreferences | Local data storage |
| HTTP | API communication |
| Git & GitHub | Version control |

## 📂 Project Structure

```text
farmer/
│
├── lib/
│   ├── app/
│   ├── core/
│   ├── features/
│   │   ├── activities/
│   │   ├── auth/
│   │   ├── chat/
│   │   ├── dashboard/
│   │   ├── disease/
│   │   ├── monitor/
│   │   ├── news/
│   │   ├── profile/
│   │   └── statistics/
│   ├── navigation/
│   └── services/
│
├── assets/
│   └── images/
│
├── Backend/
│   ├── app/
│   ├── weights/
│   │   └── best.pt  # Download or provide separately
│   ├── requirements.txt
│   └── ...
│
├── android/
├── ios/
├── web/
├── linux/
├── windows/
│
├── .env.example
├── .gitignore
├── pubspec.yaml
└── README.md
```

**Note:** Generated build files, local environment files, datasets, and trained model weights are excluded from Git to keep the repository lightweight.

## 🚀 Getting Started

### 1. Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- Python 3.10+
- Git
- Android Studio or VS Code

### 2. Clone the Repository

```bash
git clone https://github.com/khaliqsarwari2-bit/Plant-Disease-Detection.git

cd Plant-Disease-Detection
```

### 3. Configure Environment Variables

Create your local environment file:

```bash
cp .env.example .env
```

Configure the required variables:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_publishable_key

OPENROUTER_API_KEY=your_openrouter_api_key
OPENROUTER_BASE_URL=https://openrouter.ai/api/v1
OPENROUTER_MODEL=your_model_name

PLANT_DISEASE_API_BASE_URL=http://127.0.0.1:8000/
```

Replace the example values with your actual configuration.

**Important:** Never commit your actual `.env` file or private API keys to GitHub.

### 4. Install Flutter Dependencies

```bash
flutter pub get
```

### 5. Run the Flutter Application

```bash
flutter run
```

For web development:

```bash
flutter run -d chrome
```

## 🧠 Plant Disease Detection Backend

The Farmer backend provides REST API services for plant disease detection using a trained YOLOv8 model.

### Backend Requirements

- Python 3.10+
- FastAPI
- Ultralytics YOLO
- PyTorch
- Uvicorn
- Trained model weights

### 1. Navigate to Backend

```bash
cd Backend
```

### 2. Create a Virtual Environment

```bash
python3 -m venv .venv

source .venv/bin/activate
```

### 3. Install Dependencies

```bash
pip install --upgrade pip

pip install -r requirements.txt
```

### 4. Configure Model Weights

The trained model file is not included in the Git repository because of its size.

Place your model file in the following location:

```text
Backend/
└── weights/
    └── best.pt
```

Make sure the model filename and path match the backend configuration.

### 5. Start the FastAPI Server

```bash
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

### 6. Verify Backend Health

Open the following endpoint:

```text
http://127.0.0.1:8000/api/v1/health
```

A successful response should indicate that the API is running and the model is loaded.

### 7. API Documentation

Once the backend is running, access:

| Service | URL |
|---|---|
| Swagger UI | http://127.0.0.1:8000/docs |
| OpenAPI Schema | http://127.0.0.1:8000/openapi.json |
| Health Check | http://127.0.0.1:8000/api/v1/health |

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | API information |
| GET | `/api/v1/health` | Backend and model status |
| POST | `/api/v1/predict` | Detect plant diseases in an image |
| GET | `/api/v1/diseases` | Retrieve disease information |
| GET | `/api/v1/diseases/{disease_id}` | Retrieve details of a specific disease |

**Supported image formats:** JPEG, PNG, and WEBP, subject to backend validation.

## 🔐 Security

- Use Supabase publishable keys for client-side authentication.
- Never expose Supabase service role keys.
- Never commit `.env` files.
- Keep private AI provider API keys out of publicly distributed application code.
- Configure appropriate Supabase Row Level Security (RLS) policies.
- Validate uploaded images on the backend.

## ⚠️ Current Project Limitations

Farmer is an evolving educational and practical project. Some features are still under development.

- Farm activity data currently uses local SharedPreferences storage.
- Weather and IoT monitoring are not connected to live hardware.
- News screens are not yet connected to a live news service.
- AI chatbot functionality requires valid OpenRouter configuration.
- Plant disease detection depends on the trained YOLOv8 model and its supported classes.
- Model predictions should be evaluated using independent real-world images before practical agricultural use.

AI-generated predictions are decision-support information and should not be considered definitive agricultural diagnoses.

## 🔮 Future Improvements

- Real-time weather integration.
- IoT-based farm monitoring.
- Cloud storage for agricultural records.
- Improved plant disease detection and model evaluation.
- Multilingual support.
- Advanced agricultural analytics.
- Personalized AI-powered recommendations.
- Production-ready backend deployment.

## 👨‍💻 Developer

**Abdolkhaliq Sarwari**

Computer Science Student | Flutter Developer | Aspiring AI Engineer

## 📄 License

This project is currently developed for educational and practical purposes. A formal open-source license can be added in a future release.

---

**Farmer — Smart Agriculture, Better Future.** 🌱
