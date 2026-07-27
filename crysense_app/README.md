# 👶 CrySense AI

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)
![Python](https://img.shields.io/badge/Python-3.x-yellow?logo=python)
![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi)
![TensorFlow](https://img.shields.io/badge/TensorFlow-DeepLearning-FF6F00?logo=tensorflow)
![MongoDB](https://img.shields.io/badge/MongoDB-Database-47A248?logo=mongodb)
![License](https://img.shields.io/badge/License-Educational-green)
An AI-powered baby monitoring application that detects **baby cries** and **baby facial emotions** using Deep Learning. The application is built with **Flutter** for the frontend and **FastAPI + TensorFlow** for the backend.

---
## 🌟 About the Project

CrySense AI is an AI-powered baby monitoring application designed to assist parents and caregivers by analyzing baby cries and facial expressions in real time.

The application combines **Artificial Intelligence**, **Machine Learning**, and **Computer Vision** to identify different baby emotions and cry patterns, helping caregivers understand a baby's needs more effectively.

This project was developed as an academic project to demonstrate the practical application of AI technologies in healthcare and childcare.

### 🎯 Objectives

- Detect baby cries using Deep Learning
- Analyze baby facial emotions using Computer Vision
- Provide instant AI-based predictions
- Maintain baby profiles securely
- Offer a modern and user-friendly mobile application
## ✨ Features

## ✨ Key Features

### 🎤 AI-Powered Baby Cry Detection
- Detects different baby cry patterns using Deep Learning.
- Helps caregivers understand possible baby needs.

### 😊 Baby Facial Emotion Detection
- Identifies baby facial emotions using Computer Vision.
- Provides AI-based emotion predictions.

### 👶 Baby Profile Management
- Create and manage multiple baby profiles.
- Store baby information securely.

### 🔐 Secure Authentication
- User login and authentication system.
- Secure access to personal baby profiles.

### 📊 Intelligent Prediction Results
- Displays confidence scores.
- Provides meaningful AI-generated insights.

### 💜 Stress Relief Section
- Includes calming activities and relaxation features for parents.
- Designed to reduce caregiver stress.

### 🤖 AI Parenting Assistant Chatbot
- AI-powered chatbot to assist parents with baby-related questions.
- Provides quick guidance, suggestions, and general parenting support.
- Enhances the user experience by offering instant assistance within the application.
---

## 🏗️ System Architecture

```text
                  User
                    │
                    ▼
          Flutter Mobile Application
                    │
      ┌─────────────┼─────────────┐
      ▼             ▼             ▼
 Authentication  AI Chatbot   Baby Profile
      │             │             │
      └─────────────┼─────────────┘
                    │
                    ▼
           FastAPI Backend Server
                    │
     ┌──────────────┼─────────────────┐
     ▼              ▼                 ▼
 Cry Detection  Emotion Detection   MongoDB
    Model            Model          Database
     │                │
     └──────────┬─────┘
                ▼
         AI Prediction Results
```
## 📦 Project Modules

### 📱 Flutter Mobile Application
- Beautiful and responsive user interface
- Authentication system
- Baby profile management
- AI prediction screens
- Stress relief activities
- AI Parenting Assistant Chatbot

---

### ⚙️ FastAPI Backend
- RESTful API development
- Authentication APIs
- Baby profile APIs
- Cry analysis APIs
- Facial emotion detection APIs

---

### 🎤 AI Cry Detection Module
- Audio preprocessing using Librosa
- MFCC feature extraction
- Deep Learning-based cry classification
- Confidence score generation

---

### 😊 AI Facial Emotion Detection
- Face detection
- Baby face verification
- Emotion recognition
- AI prediction results

---

### 🤖 AI Parenting Assistant
- Answers baby care questions
- Provides parenting guidance
- Offers suggestions based on user queries
- Improves overall user experience

---

## ❤️ Why CrySense AI?

Every baby communicates differently, and understanding their needs can be challenging—especially for new parents.

CrySense AI was developed to bridge this communication gap by combining Artificial Intelligence, Machine Learning, and Computer Vision into a smart baby monitoring system.

Instead of simply notifying parents that a baby is crying, CrySense AI aims to provide meaningful insights by analyzing cry patterns and facial expressions, helping caregivers respond more effectively and confidently.

### 🌍 Real-World Impact

- 👶 Helps parents better understand their baby's needs
- 🧠 Uses AI to support informed caregiving
- ❤️ Reduces stress and anxiety for caregivers
- 📱 Provides an intelligent and easy-to-use mobile solution
- 🚀 Demonstrates the practical application of AI in healthcare and childcare

## 🛠 Tech Stack
### 🗄️ Database
- User accounts
- Baby profiles
- Prediction history
- Secure data storage using MongoDB

### Frontend
- Flutter
- Dart

### Backend
- FastAPI
- Python

### AI / ML
- TensorFlow
- OpenCV
- NumPy
- Librosa

### Database
- MongoDB

---

## 📂 Project Structure

```text
CrySense-AI/
│
├── crysense_app/          # Flutter Application
│
├── crysense_backend/      # FastAPI Backend
│
└── README.md
```

---

## 🚀 Getting Started

### Clone Repository

```bash
git clone https://github.com/tanvi0121-dev/CrySense-AI.git
```

### Flutter

```bash
cd crysense_app
flutter pub get
flutter run
```

### Backend

```bash
cd crysense_backend
pip install -r requirements.txt
uvicorn main:app --reload
```

---

## 🚀 Future Enhancements

- 📡 Real-time baby monitoring
- ☁️ Cloud deployment for AI models
- 🔔 Push notifications for important alerts
- 📈 Baby growth and health analytics dashboard
- 🌐 Multi-language support
- ⌚ Smartwatch integration for instant notifications
- 🤖 Smarter AI Parenting Assistant with personalized recommendations
- 📹 Live video streaming and remote monitoring
- 🧠 Improved AI models with higher prediction accuracy
- 🩺 Integration with healthcare professionals and pediatric recommendations

## 👩‍💻 Team

- Tanvi Bane
- Uma Shukla
- Ananya Shinde

---

## 📌 Project Status

🚧 Under Development

---

## 📄 License

This project is created for educational and academic purposes.
