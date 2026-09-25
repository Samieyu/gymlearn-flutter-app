# GymLearn - Flutter Gym Learning Mobile Apps

GymLearn is a Flutter-based gym learning platform built for Android, featuring two dedicated mobile applications and a shared package powered by Firebase.

## Project Structure

```
AXUM gym app/
├── gym_shared/          # Shared Dart package: models (Exercise, Category), GymLearn dark theme, badges, ExerciseDetailView
├── gym_user_app/        # User Mobile App: onboarding, responsive home screen, categories, search, saved exercises
├── gym_admin_app/       # Admin Mobile App: secure login, full CRUD exercise management, preview mode
├── firestore.rules      # Cloud Firestore security rules (public read, admin write)
├── storage.rules        # Cloud Storage security rules (public read, admin upload)
└── .gitignore
```

## Tech Stack & Design System
- **Framework**: Flutter / Dart (Android-first responsive layout)
- **Design System**: GymLearn Dark Theme (Deep navy `#0F172A`, Neon lime `#CCFF00`, 16px rounded cards, Material 3)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Routing**: `go_router`
- **Backend**: Firebase Auth, Cloud Firestore, Cloud Storage (Spark Free Tier)
- **Video Player**: `youtube_player_flutter` (Embedded YouTube links)
