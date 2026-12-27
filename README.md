# 🚌 College Bus Tracker App

A real-time college bus tracking application developed using **Flutter and Firebase**. The application helps students track college buses, allows drivers to share their live locations, and enables administrators to manage buses and drivers.

## ✨ Features

### 👨‍🎓 Student
- View available college buses.
- Track bus locations in real time.
- View bus routes on an interactive map.
- Get an estimated travel time to the bus.

### 🚌 Driver
- Driver login.
- Choose which bus to drive.
- Share live GPS location.
- Start and stop location tracking.
- Update bus location automatically.

### 👨‍💼 Admin
- Admin login.
- Add, view, and delete buses.
- Add, view, and delete drivers.
- Monitor bus tracking status.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Core | Firebase integration |
| Cloud Firestore | Real-time database |
| Geolocator | GPS location tracking |
| Flutter Map | Interactive maps |
| OpenStreetMap | Map data |
| OSRM API | Route calculation and distance |
| HTTP | API communication |

## 📸 Screenshots

Add your application screenshots here.

| Login Screen | Student Map |
|---|---|
| Add screenshot | Add screenshot |

| Driver Screen | Admin Dashboard |
|---|---|
| Add screenshot | Add screenshot |

## 📂 Project Structure

```text
lib/
├── main.dart
├── firebase_options.dart        # not in the repository, see step 4
├── login_screen.dart
├── bus_list_screen.dart
└── screens/
    ├── splash_screen.dart
    ├── driver_screen.dart
    ├── map_screen.dart
    ├── admin_dashboard.dart
    ├── manage_buses_menu.dart
    ├── view_buses_screen.dart
    ├── add_bus_screen.dart
    ├── edit_delete_bus_screen.dart
    ├── manage_driver_menu.dart
    ├── view_drivers_screen.dart
    ├── add_driver_screen.dart
    ├── edit_delete_driver_screen.dart
    └── confirm_delete.dart
```

## 🚀 Installation & Setup

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/Lordrick22447/bus_tracker_app.git
```

### 2. Navigate to the Project

```bash
cd bus_tracker_app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

- Create a Firebase project.
- Enable Cloud Firestore.
- Install the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup), then run this in the project folder:

```bash
flutterfire configure
```

This creates `lib/firebase_options.dart` and `android/app/google-services.json`. They contain API keys, so they are not included in this repository.

### 5. Run the Application

```bash
flutter run
```

## 📱 Build APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 🔮 Future Improvements

- Smooth bus marker movement on the map.
- Improved ETA accuracy.
- Push notifications for students.
- Enhanced admin dashboard.
- Improved driver availability monitoring.

## 👨‍💻 Developer

**GitHub:** [Lordrick22447](https://github.com/Lordrick22447)

---

*Developed as an academic project to improve college transportation tracking and management.*
