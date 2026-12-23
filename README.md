# 🌱 Farmer — Smart Agriculture & Plant Disease Detection

**Farmer** is a smart agriculture application designed to help farmers manage agricultural activities, monitor farm information, and detect plant diseases using Artificial Intelligence.

The project combines a Flutter application, Supabase authentication, an AI-powered chatbot, and a FastAPI backend for plant disease detection.

## ✨ Features

### 📱 Flutter Application

- **Authentication:** Secure email/password registration and login using Supabase.
- **Password Recovery:** Reset forgotten passwords.
- **Dashboard:** Centralized farm management interface.
- **Farm Management:** Manage planting and harvesting activities.
- **Statistics:** View agricultural activity statistics.
- **Plant Disease Detection:** Select and upload plant images for disease analysis.
- **AI Chatbot:** Interact with an AI-powered agricultural assistant.
- **Monitor:** Access farm monitoring features.
- **News:** Agricultural news interface.
- **User Profile:** View account information and sign out.

### 🤖 AI & Backend

- FastAPI-based REST API.
- Deep Learning-based plant disease classification.
- Image upload and prediction endpoints.
- Disease information and metadata catalog.
- Model health and readiness monitoring.
- Integration with the Flutter application.

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application |
| Dart | Application development |
| Supabase | Authentication and backend services |
| Python | AI backend development |
| FastAPI | REST API |
| PyTorch | Deep Learning |
| CNN | Plant disease classification |
| OpenRouter | AI chatbot provider |
| SharedPreferences | Local data storage |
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
│   ├── requirements.txt
│   └── ...
│
├── .env.example
├── .gitignore
├── pubspec.yaml
└── README.md
```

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
cd farmer
```

### 3. Configure Environment Variables

Copy the example environment file:

```bash
cp .env.example .env
```

Configure the required variables:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_publishable_key

OPENROUTER_API_KEY=your_api_key
OPENROUTER_BASE_URL=https://openrouter.ai/api/v1
OPENROUTER_MODEL=your_model

PLANT_DISEASE_API_BASE_URL=http://127.0.0.1:8000/
```

**Important:** Never commit your actual `.env` file or private API keys to GitHub.

### 4. Install Flutter Dependencies

```bash
flutter pub get
```

### 5. Run the Flutter Application

```bash
flutter run
```

## 🧠 Plant Disease Detection Backend

The backend provides REST API services for plant disease prediction.

### Backend Requirements

- Python 3.10+
- FastAPI
- PyTorch
- Uvicorn
- Original trained model weights

### 1. Navigate to Backend

```bash
cd Backend
```

### 2. Create Virtual Environment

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

Place the trained model file in the expected location:

```text
Backend/
└── weights/
    └── plant_disease_model_1_latest.pt
```

The model weights are required for inference.

### 5. Start FastAPI Server

```bash
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

### 6. API Documentation

Once the backend is running, access:

| Service | URL |
|---|---|
| Swagger UI | http://127.0.0.1:8000/docs |
| OpenAPI | http://127.0.0.1:8000/openapi.json |
| Health Check | http://127.0.0.1:8000/api/v1/health |

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | API information |
| GET | `/api/v1/health` | Backend and model status |
| POST | `/api/v1/predict` | Predict plant disease |
| GET | `/api/v1/diseases` | List supported diseases |
| GET | `/api/v1/diseases/{disease_id}` | Get disease information |

**Supported image formats:** JPEG, PNG, WEBP.

**Maximum image size:** 10 MB.

## 🔐 Security

- Supabase publishable keys are intended for client-side use.
- Never expose Supabase service role keys.
- Never commit `.env` files.
- Private AI provider API keys should be stored on a secure backend in production.
- Apply appropriate Supabase Row Level Security (RLS) policies.

## ⚠️ Current Project Limitations

This version is an evolving project. Some features are currently implemented as local prototypes.

- Farm activities use local SharedPreferences storage.
- Weather and IoT monitoring are not connected to live hardware.
- News screens are not yet connected to a live news service.
- AI chatbot functionality requires valid provider configuration.
- Plant disease predictions depend on the trained model and should be validated using independent real-world images.

AI predictions should be treated as decision-support information, not definitive agricultural diagnoses.

## 🔮 Future Improvements

- Real-time weather integration.
- IoT-based farm monitoring.
- Cloud database for agricultural records.
- Improved plant disease detection models.
- Multilingual support.
- Advanced agricultural analytics.
- Personalized AI recommendations.
- Production-ready deployment.

## 👨‍💻 Developer

**Abdolkhalik Sarwari**

Computer Science Student | Flutter Developer | Aspiring AI Engineer

## 📄 License

This project is currently developed for educational and practical purposes. A formal open-source license can be added in a future release.

---

**Farmer — Smart Agriculture, Better Future.** 🌱