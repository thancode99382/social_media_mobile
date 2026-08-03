# Codebase Overview — social_media_mobile

> A Flutter social media app ("Zutto") built with clean architecture and Riverpod.

## 1. Project Overview

| | |
|---|---|
| **Name** | `social_media_mobile` |
| **Type** | Flutter mobile app (Android / iOS / Web / Desktop) |
| **Architecture** | Clean architecture (feature-layered) |
| **State / DI** | Riverpod (`flutter_riverpod`) |
| **Navigation** | `go_router` |
| **Backend** | Firebase (Auth + Firestore) |

## 2. Tech Stack

| Category | Packages |
|---|---|
| **Core** | `flutter` (SDK ^3.5.3), Dart ^3.5.3 |
| **Backend** | `firebase_core`, `firebase_auth`, `cloud_firestore` |
| **State / DI** | `flutter_riverpod` |
| **Navigation** | `go_router` |
| **UI** | `flutter_screenutil` (responsive), `google_fonts` (Nunito), `cupertino_icons` |
| **Local storage** | `shared_preferences` |
| **Dev** | `flutter_lints` |

## 3. Directory Structure

```
lib/
├── main.dart                 # Entry point — Firebase init, ProviderScope
├── firebase_options.dart     # Generated Firebase config
├── core/                     # Cross-cutting: theme, constants, errors, storage, extensions
│   ├── constants/            # app_constants, firebase_constants, image_constants (empty)
│   ├── errors/               # error_handler, exceptions, failures (empty)
│   ├── extension/            # context_extensions
│   ├── storage/              # prefs_service
│   └── theme/                # app_colors, app_font, app_font_theme, app_theme
├── data/                     # Models, datasources, repository implementations
│   ├── datasources/remote/firebase/
│   │   ├── auth/             # firebase_auth_datasource
│   │   ├── firestore/        # firestore_datasource (empty)
│   │   ├── messaging/        # firebase_messaging_datasource (empty)
│   │   └── storage/          # firebase_storage_datasource (empty)
│   ├── models/               # user_model
│   └── repositories/         # auth_repository_impl, user_repository_impl (empty)
├── domain/                   # Entities, repository interfaces, use cases
│   ├── entities/             # user
│   ├── repositories/         # auth_repository, user_repository (empty)
│   └── usecases/
│       ├── auth/             # login, logout, register
│       └── user/             # get_user_profile (empty)
└── presentation/             # Navigation, providers, viewmodels, views
    ├── navigation/           # app_router, bottom_navigation (empty), route_names
    ├── providers/            # auth_provider
    ├── viewmodels/           # auth_vm
    └── views/
        ├── auth/             # auth_view, login_view, signup_view + widgets/
        ├── home/             # home_screen
        ├── profile/          # person_info_screen
        └── tabs/             # home/, messages/, notifications/, profile/
```

## 4. Architecture & Data Flow

Clean architecture with a strict dependency rule — `presentation` → `domain` ← `data`:

```
Views (UI) → ViewModels (AuthVM) → UseCases → Repositories (interfaces)
   ↑                                                    ↓
Providers (Riverpod DI) ←─── Repository Impls ←─── Datasources (Firebase)
```

- **Domain** defines entities, repository interfaces, and use cases (no Flutter/Firebase imports).
- **Data** implements the interfaces, mapping Firestore models ↔ domain entities.
- **Presentation** consumes domain through Riverpod providers.

## 5. Key Implementation Details

### 5.1 Entry (`lib/main.dart`)
- Initializes Firebase, wraps the app in `ProviderScope`.
- `MyApp` loads persisted auth state via `AuthVM.init()` before building the UI.
- Uses `ScreenUtilInit` with a 375×812 design size and light/dark themes.

### 5.2 Domain Layer
- **`User`** entity: `uid`, `email`, `username`, `photoUrl`, `createdAt`.
- **`AuthRepository`** interface: `login`, `register`, `logout`.
- Use cases: `LoginUseCase`, `RegisterUseCase`, `LogoutUseCase` — thin wrappers around the repository.
- `UserRepository` and `GetUserProfileUseCase` exist but are **empty stubs**.

### 5.3 Data Layer
- **`UserModel`** with `fromMap` / `toMap` / `toEntity` and Firestore `Timestamp` handling.
- **`FirebaseAuthDatasourceImpl`** implements login/register/logout; on register it creates the Firebase Auth user **and writes a doc to the `users` collection in Firestore**.
- **`AuthRepositoryImpl`** maps models ↔ entities.
- `UserRepositoryImpl`, `FirestoreDatasource`, messaging and storage datasources are **empty placeholders** — scaffolded but not implemented.

### 5.4 Error Handling (`lib/core/errors/`)
- **`AppException`** — base application exception.
- **`ErrorHandler`** maps Firebase Auth errors (`invalid-email`, `wrong-password`, `weak-password`, etc.) and Firestore errors into user-friendly messages.

### 5.5 Presentation
- **Navigation** (`app_router.dart`): `go_router` with `StatefulShellRoute.indexedStack` for the 4 bottom-nav tabs (Home, Messages, Notifications, Profile), custom `SlideRouteTransition` page transitions, and auth-based redirect logic.
- **ViewModels** (`auth_vm.dart`): `AuthVM` (ChangeNotifier) exposing `loading`, `error`, `currentUser`, `isLoggedIn`; persists login state via `PrefsService` (SharedPreferences).
- **Providers** (`auth_provider.dart`): wires datasource → repository → use cases → VM.
- **Views**:
  - `AuthView` / `LoginScreen` / `SignupView` — full auth UI with validation, password visibility toggle, and social buttons (Apple/Google/Facebook — stubbed with SnackBars).
  - `HomeScreen` — shell with gradient-icon bottom nav.
  - `HomeTab` — "Zutto" header, `StoriesSection` (10 stories with gradient ring painter + add-new), `PostsFeed` (mock posts using picsum images).
  - `MessagesTab`, `NotificationTab`, `ProfileTab` — use **hardcoded mock data** (`MessageData`, `NotificationData` classes; Facebook-hosted profile images).
  - `PersonInfoScreen` — placeholder screen.

## 6. Notable Observations / TODOs

- **Mock data everywhere**: posts, messages, notifications, and profile are hardcoded placeholders — no Firestore reads implemented yet.
- **Empty / dead files**: `failures.dart`, `app_constants.dart`, `firebase_constants.dart`, `image_constants.dart`, `bottom_navigation.dart`, `user_repository_impl.dart`, and all firestore/messaging/storage datasources.
- **Minor issues**:
  - Debug `print` left in the register flow (`firebase_auth_datasource.dart`).
  - Signup "Name" field uses `keyboardType: TextInputType.emailAddress`.
  - `test/widget_test.dart` still tests the default counter app — it would fail against `MyApp`.
  - Duplicate `subtitleMuted` defined in both `AppFonts` and `AppFontTheme`.
  - Login "Sign Up" link nests a `TextButton` inside a `GestureDetector`.

## 7. Status Summary

The app is essentially a **front-end shell with working Firebase email/password auth**. The social feed, messaging, and notifications are UI mockups waiting for backend wiring.
