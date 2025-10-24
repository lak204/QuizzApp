# Simple Quiz App

A Flutter application that allows users to import Excel files and take quizzes offline, with optional Supabase integration for cloud sync.

## Features

- 📱 Cross-platform Flutter app (iOS & Android)
- 📊 Import quizzes from Excel files
- 🧠 Take quizzes offline
- ☁️ Optional Supabase cloud sync
- 🎨 Material Design 3 UI
- 🏗️ MVVM Architecture with Provider
- 🔒 Enterprise-grade security (RLS, MFA, Password Protection)

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK (comes with Flutter)
- Android Studio / VS Code
- Git

### 2. Environment Configuration

1. Copy the environment template:
   ```bash
   cp env_template.txt .env
   ```

2. Edit `.env` file with your actual values:
   ```env
# SUPABASE CONFIGURATION - Only required keys
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_supabase_anon_key

# Optional: For server-side/background tasks only. Do NOT ship in client apps
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# API CONFIGURATION
API_BASE_URL=https://your-project.supabase.co

# APP CONFIGURATION
APP_NAME=QuizzApp
APP_VERSION=1.0.0
DEBUG_MODE=true
ENVIRONMENT=development
ENABLE_SUPABASE=true

### 3. Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd simple-quiz-app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── core/                     # Core shared components
│   ├── config/              # Configuration files
│   ├── constants/           # Constants
│   ├── utils/               # Utilities
│   └── base/                # Base classes
├── data/                    # Data layer
│   ├── local/               # SQLite database
│   ├── network/             # Network services
│   ├── response/            # API response handling
│   └── services/            # External services (Supabase)
├── models/                  # Data models
├── repository/              # Repository layer
├── view_models/             # ViewModel layer
├── views/                   # UI layer
│   ├── screens/             # Main screens
│   └── widgets/             # Reusable widgets
└── routes/                  # Navigation
```

## Architecture

The app follows **MVVM (Model-View-ViewModel)** pattern with:
- **Provider** for state management
- **Repository Pattern** for data abstraction
- **SQLite** for local storage
- **Supabase** for cloud sync (optional)

## Security

- Environment variables are stored in `.env` file (not committed to git)
- API keys and secrets are loaded at runtime
- Supabase handles authentication and authorization

## Development

### Running Tests
```bash
flutter test
```

### Code Analysis
```bash
flutter analyze
```

### Building for Production
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```


### Supabase Security (October 2025 Update)

All security warnings have been addressed! The database now has:
- ✅ Row Level Security (RLS) on all tables
- ✅ Secure functions with immutable search_path
- ✅ Views using proper permission context
- ✅ MFA (Multi-Factor Authentication) support
- ✅ Leaked password protection via HaveIBeenPwned

