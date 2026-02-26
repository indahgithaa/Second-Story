# Second Story

<img src="assets/images/screenshot1.png" width="22%" />
<img src="assets/images/screenshot2.png" width="22%" />
<img src="assets/images/screenshot3.png" width="22%" />
<img src="assets/images/screenshot4.png" width="22%" />

Second Story is an e-commerce mobile application for buying and selling used books. The platform connects sellers and buyers in a secure and user-friendly environment.

### User Roles
- **Admin**
  - Manage the overall system
  - Verify users
  - Moderate products and transactions

- **Seller**
  - Add and manage used book listings
  - Update product details and pricing
  - Manage incoming orders

- **Buyer**
  - Browse and search for used books
  - Purchase available books
  - Leave reviews and ratings

## Features
- Role-based authentication and authorization
- Product listing management
- Secure transaction handling
- Order tracking
- Review and rating system

## Architecture

The project uses a modular, feature-based architecture:
- **lib/components/**: Reusable UI components (avatar, button, card, etc.)
- **lib/controllers/**: State management and business logic (GetX)
- **lib/services/**: Data access, repositories, and API integration
- **lib/di/**: Dependency injection setup (GetIt)
- **lib/screens/**: UI screens grouped by user role (admin, buyer, seller, shared)
- **lib/routes/**: App routing and navigation
- **lib/config/**: Configuration files (e.g., Supabase)
- **lib/resources/**: Constants and static resources
- **lib/styles/**: App-wide styles (colors, text styles)
- **lib/utils/**: Utility functions

The app uses the repository pattern for data access and separates logic by user roles (admin, seller, buyer, shared).

## Tech Stack
- **Flutter** (UI framework)
- **Dart** (programming language)
- **Firebase** (Auth, Firestore, Functions)
- **Supabase** (alternative backend)
- **Dio** (networking)
- **GetX** (state management, navigation)
- **GetIt** (service locator for DI)
- **Dartz** (functional programming helpers)
- **Shared Preferences** (local storage)
- **Other libraries:** cupertino_icons, flutter_svg, image_picker, etc.

## Requirements
- Flutter SDK >= 3.10.1
- Dart SDK >= 3.10.1
- Android Studio or Xcode (for mobile builds)

## Getting Started
1. Clone this repository:
	```bash
	git clone <repo-url>
	cd 26-onboarding-mobile-indah
	```
2. Install dependencies:
	```bash
	flutter pub get
	```
3. Run the app:
	```bash
	flutter run
	```

## Folder Structure
- `lib/` - Main source code
- `assets/` - Images, fonts, etc.
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` - Platform-specific code
- `test/` - Test files

## License
This project is licensed. See the LICENSE file for details.