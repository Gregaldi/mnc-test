# MNC Technical Test - Member Management App

This is a Flutter application for managing members, implemented as part of the technical test.

## Project Structure

The project follows a Feature-based architecture with clean separation of concerns:
- `lib/core`: Shared components (Networking, Storage, Constants).
- `lib/features/auth`: Authentication feature (Login, Register).
- `lib/features/member`: Member management feature (List, Create).

State Management: `flutter_bloc`
Networking: `dio`
Storage: `hive` (NoSQL Local DB)

## Setup Instructions (Using FVM)

This project uses [FVM (Flutter Version Management)](https://fvm.app/) to ensure consistent Flutter versions.

1. **Setup Flutter Version**:
   ```bash
   fvm install
   fvm use
   ```

2. **Initialize the Project**:
   Since the project structure was created manually, you may need to generate platform-specific files:
   ```bash
   # No need to cd if you are already in the root
   fvm flutter create .
   ```

3. **Install Dependencies**:
   ```bash
   fvm flutter pub get
   ```

4. **Configure Native Permissions**:
   The app uses `image_picker` for uploading KTP. You need to add the following permissions:

   **iOS** (`ios/Runner/Info.plist`):
   ```xml
   <key>NSPhotoLibraryUsageDescription</key>
   <string>Need access to upload KTP photo</string>
   <key>NSCameraUsageDescription</key>
   <string>Need access to take KTP photo</string>
   ```

   **Android** (`android/app/src/main/AndroidManifest.xml`):
   Usually handled automatically, but ensure `READ_EXTERNAL_STORAGE` is available if targeting older SDKs.

5. **Run the App**:
   ```bash
   fvm flutter run
   ```

## Configuration

- **API Base URL**: Configured in `lib/core/constants/api_endpoints.dart`.
  - Default: `https://api-test.partaiperindo.com/api/v1`

## Notes on Requirements

The implementation is based on the provided Postman collection (`API Flutter - Member Management.postman_collection.json`) and standard Flutter practices.
The PDF requirements file (`Technical Test Flutter Mobile Developer.pdf`) could not be read directly. If there are specific UI layouts or additional logic required by the PDF that differs from the Postman collection, please let me know.

## Features

- **Authentication**: Login and Register with JWT persistence.
- **Member List**: View all members.
- **Create Member**: Form with validation and file upload (KTP).
