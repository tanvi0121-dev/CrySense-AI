# 👶 CrySense AI

![Flutter](https://img.shields.io/badge/Flutter-Mobile%20App-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-Programming%20Language-0175C2?logo=dart&logoColor=white)
![Python](https://img.shields.io/badge/Python-Backend-3776AB?logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-REST%20API-009688?logo=fastapi&logoColor=white)
![TensorFlow](https://img.shields.io/badge/TensorFlow-Deep%20Learning-FF6F00?logo=tensorflow&logoColor=white)
![OpenCV](https://img.shields.io/badge/OpenCV-Computer%20Vision-5C3EE8?logo=opencv&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Database-47A248?logo=mongodb&logoColor=white)

> **An AI-powered baby monitoring application for Baby Cry Detection, Facial Emotion Recognition, and an AI Parenting Assistant.**

---

## 🌟 About CrySense AI

**CrySense AI** is an AI-powered mobile application designed to assist parents and caregivers in understanding a baby's needs through **audio cry analysis** and **facial emotion recognition**.

The application combines:

- 🤖 Artificial Intelligence
- 🧠 Machine Learning & Deep Learning
- 🎤 Audio Processing
- 👁️ Computer Vision
- 📱 Mobile Application Development
- 🌐 REST APIs
- 🗄️ Database Management

CrySense AI analyzes baby cry patterns and facial expressions to provide AI-based insights through an easy-to-use mobile application.

---

## 🎓 Academic Project

**CrySense AI was developed as a Diploma Final Year Project in Computer Engineering.**

The project demonstrates the practical implementation and integration of Artificial Intelligence, Machine Learning, Computer Vision, audio processing, mobile application development, backend APIs, and database technologies into a single application.

---

## 🎯 Objectives

- 🎤 Detect and analyze baby cries using Deep Learning.
- 😊 Recognize baby facial emotions using Computer Vision.
- 👶 Verify that the detected face belongs to a baby.
- 🤖 Provide an AI-powered Parenting Assistant.
- 📊 Present understandable AI prediction results.
- 👨‍👩‍👧 Help parents and caregivers better understand possible baby needs.
- 📱 Provide all major functionality through a mobile application.

---

# ✨ Key Features

## 🎤 AI Baby Cry Detection

CrySense AI analyzes baby audio recordings using an AI model to classify different cry-related patterns.

The audio processing pipeline includes:

- Audio preprocessing
- MFCC feature extraction
- Deep Learning-based classification
- Confidence-based prediction
- Baby cry analysis

---

## 😊 Baby Facial Emotion Detection

The application uses Computer Vision and Deep Learning to analyze a baby's facial expression.

The vision pipeline includes:

- Face detection
- Baby face verification
- Facial emotion recognition
- Prediction confidence
- AI-based result generation

---

## 🤖 AI Parenting Assistant

CrySense AI includes an AI-powered chatbot designed to provide parents with quick assistance and general baby-care guidance.

The chatbot allows users to:

- Ask baby-related questions
- Get instant responses
- Receive general parenting guidance
- Interact with the application through a conversational interface

---

## 👶 Baby Profile Management

Users can create and manage baby profiles within the application.

The system is designed to keep baby-related information organized and associated with the appropriate profile.

---

## 🔐 Authentication

The application includes a user authentication system to provide controlled access to user-specific functionality.

---

## 💜 Stress Relief Activities

CrySense AI also includes activities designed to help parents and caregivers relax, including:

- 🌧️ Relaxing sounds
- 🫁 Breathing exercises
- ✏️ Interactive activities
- 🎈 Stress-relief activities

---

# 🏗️ System Architecture

```text
                         👤 User
                           │
                           ▼
                ┌─────────────────────┐
                │  Flutter Mobile App │
                └──────────┬──────────┘
                           │
          ┌────────────────┼────────────────┐
          │                │                │
          ▼                ▼                ▼
   👶 Baby Profile    🤖 AI Chatbot    🔐 Authentication
          │                │                │
          └────────────────┼────────────────┘
                           │
                           ▼
                ┌─────────────────────┐
                │   FastAPI Backend   │
                └──────────┬──────────┘
                           │
              ┌────────────┼────────────┐
              │            │            │
              ▼            ▼            ▼
       🎤 Cry Analysis  😊 Vision    🗄️ MongoDB
           Model         Model        Database
              │            │
              └──────┬─────┘
                     ▼
              📊 AI Predictions
                     │
                     ▼
                📱 Mobile App
```

---

# 🧩 Project Modules

### 📱 Flutter Mobile Application

- User interface
- Authentication screens
- Baby profile management
- Audio analysis interface
- Video analysis interface
- Prediction result screens
- AI chatbot
- Stress relief activities

### ⚙️ FastAPI Backend

- REST API
- Authentication routes
- Baby profile routes
- Cry analysis routes
- Vision analysis routes
- AI prediction processing
- Database communication

### 🎤 Cry Analysis Module

- Audio preprocessing
- MFCC extraction
- AI-based classification
- Confidence analysis
- Baby cry prediction

### 👁️ Vision Analysis Module

- Video/frame processing
- Face detection
- Baby face classification
- Facial emotion recognition
- Prediction generation

### 🤖 AI Parenting Assistant

- Conversational interaction
- Baby-related questions
- General parenting assistance
- Instant AI responses

### 🗄️ Database

MongoDB is used for application data management, including user and baby profile information.

---

# 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| 📱 Frontend | Flutter, Dart |
| ⚙️ Backend | Python, FastAPI |
| 🧠 AI / ML | TensorFlow, Keras |
| 👁️ Computer Vision | OpenCV |
| 🎤 Audio Processing | Librosa |
| 🔢 Numerical Processing | NumPy |
| 🗄️ Database | MongoDB |
| 🔐 Authentication | Firebase Authentication |
| 🌐 API Communication | REST API |

---

# 📂 Project Structure

```text
CrySense-AI/
│
├── crysense_app/
│   │
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── theme/
│   │   ├── widgets/
│   │   └── main.dart
│   │
│   ├── assets/
│   ├── android/
│   ├── ios/
│   ├── linux/
│   ├── macos/
│   ├── web/
│   ├── windows/
│   ├── pubspec.yaml
│   └── README.md
│
├── crysense_backend/
│   │
│   ├── auth/
│   ├── baby/
│   ├── core/
│   ├── cry/
│   ├── vision/
│   ├── main.py
│   ├── requirements.txt
│   └── package.json
│
├── .gitignore
└── README.md
```

---

# 🚀 Getting Started

## 1. Clone the Repository

```bash
git clone https://github.com/tanvi0121-dev/CrySense-AI.git
```

```bash
cd CrySense-AI
```

---

## 2. Run the Flutter Application

Navigate to the Flutter project:

```bash
cd crysense_app
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

---

## 3. Set Up the Backend

Navigate to the backend:

```bash
cd ../crysense_backend
```

Create a Python virtual environment:

```bash
python -m venv venv
```

Activate it on Windows:

```bash
venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Start the FastAPI server:

```bash
uvicorn main:app --reload
```

The API can then be accessed through the local development server.

---

# ⚠️ AI Models & Dataset

The trained AI models and development datasets are **not included in this public repository**.

This is intentional to:

- Keep the repository lightweight
- Avoid committing large model files
- Avoid committing development datasets
- Keep the public repository focused on source code

You may need to provide the required trained models and configuration separately when running the complete AI pipeline.

---

# 🔒 Security

Sensitive configuration files such as:

```text
.env
```

are excluded from the repository.

**Never commit API keys, database credentials, authentication secrets, or other private configuration to GitHub.**

---

# 📸 Project Screenshots

Screenshots of the application can be added here as the project showcase is prepared.

### 🏠 Home Screen

_Add screenshot here_

### 🎤 Baby Cry Detection

_Add screenshot here_

### 😊 Emotion Detection

_Add screenshot here_

### 🤖 AI Parenting Assistant

_Add screenshot here_

### 👶 Baby Profile

_Add screenshot here_

### 💜 Stress Relief

_Add screenshot here_

---

# ❤️ Why CrySense AI?

Understanding a baby's needs can be challenging because babies cannot communicate verbally.

CrySense AI explores how Artificial Intelligence can assist caregivers by analyzing two important forms of communication:

**Sound** → Baby Cry Patterns 🎤

**Expression** → Facial Emotions 😊

By combining these signals with an AI-powered mobile application, the project demonstrates how multiple AI technologies can work together to create a practical and user-friendly system.

---

# 🚀 Future Enhancements

- 📡 Real-time baby monitoring
- ☁️ Cloud deployment of AI models
- 🔔 Push notifications
- 📈 Baby analytics dashboard
- 🌐 Multi-language support
- ⌚ Smartwatch integration
- 🤖 More personalized AI Parenting Assistant
- 📹 Remote monitoring
- 🧠 Improved model accuracy
- 👨‍⚕️ Future integration with professional healthcare workflows

---

# 👩‍💻 Developed By

### **Tanvi Bane**
### **Uma Shukla**
### **Ananya Shinde**

🎓 **Diploma Final Year Project — Computer Engineering**

---

# 📌 Project Status

🚧 **Academic Project / Portfolio Project**

The project is being maintained as a portfolio demonstration of AI, mobile development, backend engineering, and computer vision.

---

# ⭐ Support

If you find this project interesting, consider giving the repository a ⭐ on GitHub.

---

## 🔗 Repository

**CrySense AI**

https://github.com/tanvi0121-dev/CrySense-AI
