# RepSync

**RepSync** is a cross-platform nutrition and fitness tracking mobile application built with **Flutter**, combining an on-device **AI Meal Scanner** (`tflite_flutter`), local-first **SQLite** persistence (`sqflite`), **Cloud Firestore** sync, and interactive **analytics graphs** (`fl_chart`).

## Problem It Solves

- **Friction in Logging Local & Plated Meals:** Generic calorie trackers often lack local food entries and require slow manual searches or constant internet access. RepSync pairs an on-device food detection model (`best.tflite`) with a local Egyptian nutrition database (`egy_nutrition.db`) and editable portion/macro cards so meals can be scanned or adjusted quickly.
- **Unreliable Connectivity & Reinstall Data Loss:** Users frequently log meals outside without internet or reinstall apps on new builds. RepSync stores data locally first in SQLite for instant offline operation, restores cached Firebase sessions offline, and syncs profile and log data with Cloud Firestore when online.
- **UI Jank During Heavy Image & Model Work:** Running image decoding, preprocessing, and TFLite inference on the main UI thread drops frames during meal scans. RepSync offloads preprocessing and inference to background isolates while keeping UI updates scoped.

## Key Architectural Decisions

- **Local-First SQLite + Cloud Firestore Sync:** Local SQLite (`sqflite`) acts as the immediate source of truth for day logging, streaks, and analytics so reads and writes stay fast offline, while Cloud Firestore backs up user profiles and logs for cross-device/reinstall recovery (`syncFromCloud`) and background synchronization.
- **Background Isolate Pipeline for ML Inference:** Image decoding, EXIF orientation correction, `640×640` letterbox padding, and tensor normalization run via `Isolate.run`, while TFLite inference runs via `IsolateInterpreter` so the main UI thread remains responsive.
- **Singleton Model Lifecycle & Scoped UI Rebuilds:** `MealScannerService` caches a single initialized interpreter across scanner sessions instead of reloading `best.tflite` on every modal open, and the scanner sheet isolates macro summary and item-card updates to avoid full-sheet rebuilds.
- **State Management & Navigation:** Uses `provider` (`UserProvider`, `LogProvider`) for reactive profile and log state and `go_router` for route transitions across authentication, onboarding, dashboard, and analytics views.

## Key Features

- **Day Logging & Macro Tracking:** Log daily meals, monitor calories, protein, carbs, fats, and fiber, track bodyweight and streaks, and manage account data safely.
- **On-Device AI Meal Scanner:** Detect food items from camera or gallery photos using a TensorFlow Lite model (`best.tflite`) with EXIF orientation handling, letterbox preprocessing, and background `Isolate` / `IsolateInterpreter` execution.
- **Egyptian Nutrition Database:** Calculate portions and macros for local foods using a bundled SQLite nutrition database (`egy_nutrition.db`).
- **Interactive Analytics & Graphs:** Inspect nutrition trends across selectable metrics and date ranges alongside bodyweight progression charts with target benchmarks.
- **Offline-First & Cloud Sync:** Persist sessions and logs locally in SQLite so logging and meal scanning work without an internet connection, syncing with Firebase Authentication and Cloud Firestore when online.

## Tech Stack

- **Mobile & UI:** Flutter, Dart, `provider`, `go_router`, `fl_chart`
- **On-Device ML & Media:** `tflite_flutter`, `image`, `image_picker`
- **Persistence & Auth:** `sqflite`, Firebase Authentication, Cloud Firestore

## Dataset & Model Acknowledgments

- **Egyptian Food Dataset:** Dataset support and reference classes from [**Caly (Egyptian Food Dataset)**](https://universe.roboflow.com/mohameds-workspace-gpmo0/caly-egyptian-food-dataset) by Mohameds Workspace on Roboflow Universe.

# Screenshots
## Target screen
![Target Screen](./assets/screenshots/target_screen.png)
![Target Screen](./assets/screenshots/target_screen2.png)
## Food logging screen
![Logging Screen](./assets/screenshots/logging_screen.png)
![Logging Screen](./assets/screenshots/logging_screen2.png)
## Uploading image
![Image Upload](./assets/screenshots/image_upload.png)
![Image Upload](./assets/screenshots/image_upload2.png)
## Dashboard screen
![Dashboard Screen](./assets/screenshots/dashboard_screen.png)
![Dashboard Screen](./assets/screenshots/dashboard_screen2.png)
## Analytics screen
![Analytics Screen](./assets/screenshots/graph_screen.png)
![Analytics Screen](./assets/screenshots/graph_screen2.png)