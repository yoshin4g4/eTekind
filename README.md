# eTekind

A Flutter project.

## Getting Started

This project is built using Flutter. To start working on it, ensure you have the Flutter SDK installed.

### Initial Setup

1. **Clone the repository:**
   ```bash
   git clone <repository_url>
   cd eTekind
   ```

2. **Install Dependencies:**
   Since dependencies are not included in the repository, you need to download them before running the code.
   ```bash
   flutter pub get
   ```

3. **Code Generation (if applicable):**
   If this project later uses code generators (like `freezed` or `json_serializable`), run:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the App:**
   ```bash
   flutter run
   ```

## Git Guidelines

A standard `.gitignore` has been included in this project to prevent unnecessary or large files (like `/build`, `.dart_tool/`, and platform-specific generated folders) from being uploaded. 
**Please do not remove standard entries from `.gitignore`** to ensure the repository remains clean.
