# Mind Map & Diagram — Navigation Screens

Implements the navigation screens shown in the supplied UI PDF:
- Main bottom navigation: Home, Mind Map, Projects, Profile
- Profile menu: My Profile, Settings, Report Bug, About, Log Out
- My Profile and Edit Profile
- Settings with interactive switches
- Report Bug form with validation
- About / Privacy Policy

## Run
Open this folder in VS Code or Android Studio, then run:
```bash
flutter pub get
flutter create .
flutter run
```
Keep `lib/main.dart` if Flutter asks about replacing it. Run on an Android emulator or USB-debugging-enabled Android phone.

Note: this is a UI prototype. Backend features (login, persistent profile changes, real screenshot picker, bug-report submission, and cloud storage) are not connected.
