# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SmartSplit is an expense-splitting application with a Node.js/Express backend and a Flutter mobile app. The backend uses MongoDB (via Mongoose) with JWT authentication. The mobile app uses GetX for routing and is structured with an MVC pattern (controllers/models directories are scaffolded but not yet implemented).

## Development Commands

### Backend

```bash
cd backend
npm install
npm run dev      # Development server with nodemon (port 3000)
npm start        # Production mode
```

No test suite is configured yet (`npm test` will exit with error).

### Mobile App (Flutter)

```bash
cd mobileapp
flutter pub get
flutter run                    # Run on connected device/emulator
flutter run -d chrome          # Run on web
flutter test                   # Run widget tests
flutter test test/widget_test.dart  # Run a single test file
flutter analyze                # Run Dart linter
```

## Architecture

### Backend (`backend/`)

ES Modules (`"type": "module"` in package.json). Entry point is `index.js` which connects to MongoDB and starts the Express server configured in `app.js`.

- **MVC pattern**: `routes/` → `controllers/` → `models/`
- **Routes** are mounted under `/api` (e.g., `/api/auth/register`, `/api/auth/login`)
- **Auth flow**: bcrypt for password hashing, JWT tokens (1-hour expiry) returned on login
- `middleware/` and `config/` directories exist but are empty (scaffolded for future use)

Key dependencies: express v5, mongoose v9, bcryptjs, jsonwebtoken, cors, dotenv

### Mobile App (`mobileapp/`)

Flutter app targeting all platforms (iOS, Android, Web, Linux, macOS, Windows).

- **Routing**: GetX (`Get.GetMaterialApp` with `GetPage` routes in `main.dart`)
- **State management**: Currently local StatefulWidget state; GetX controllers directory scaffolded but unused. Provider and go_router are installed but unused.
- **HTTP client**: Dio is installed but not yet integrated with the backend
- **Views** are in `lib/view/` organized by feature: `auth/`, `dashboard/`, `groups/`, `expense/`, `analytics/`, `settings/`, `onboarding/`, `widgets/`
- **Design system**: Material3 with primary color #D4C857 (gold), Poppins font (via google_fonts), custom gradients using palette (#6A1F3B deep purple, #481535, #D4C857 gold, #E8D9E6 lavender)
- **Charts**: fl_chart for analytics visualizations
- **Date formatting**: intl package

### Current Integration Status

The frontend and backend are not yet connected. The backend serves auth endpoints and the mobile app has UI screens with hardcoded data. API integration via Dio is pending.
