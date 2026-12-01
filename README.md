# 🌱 PlantPal — Smart Plant Care Application

PlantPal is a Flutter-based mobile application designed to help users take care of their houseplants through plant management, care tracking, and IoT sensor integration.

The project combines mobile application development with Firebase backend services and ESP32-based hardware to provide a convenient plant monitoring experience.

> **Project status:** In active development.

## ✨ Features

- **Plant Management** — Add, edit, and delete plants.
- **Plant Library** — Browse plant information and care recommendations.
- **Care Tracking** — Record watering events and monitor plant care history.
- **Sensor Monitoring** — Collect environmental data such as soil moisture, temperature, humidity, and light levels.
- **IoT Integration** — Connect ESP32 sensors to the application.
- **Firebase Integration** — Use Firebase services for authentication and data management.
- **Risk Assessment** — Analyze available plant and sensor data to identify potential care issues.


## 📱 Screenshots

### Home Screen
![PlantPal Home](screenshots/home.jpg)
![PlantPal Home](screenshots/home2.jpg)

### Plant Details
![Plant Details](screenshots/plant_details.jpg)

### Plant Library
![Plant Library](screenshots/plant_library.jpg)

### Sensor Monitoring
![Sensor Monitoring](screenshots/sensor_monitoring.jpg)


## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Plant and application data |
| Firebase Realtime Database | Real-time sensor data |
| ESP32 | IoT sensor integration |
| Git & GitHub | Version control and source code management |

## 🏗️ Project Structure

```text
lib/
├── models/       # Application data models
├── screens/      # Application screens
├── services/     # Firebase, authentication and IoT services
├── widgets/      # Reusable UI components
├── app.dart      # Application configuration
└── mock_repository.dart
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Firebase project configuration

### Installation

1. Clone the repository:

```bash
git clone https://github.com/yantaarr/PlantPal.git
```

2. Navigate to the project directory:

```bash
cd PlantPal
```

3. Install dependencies:

```bash
flutter pub get
```

4. Configure your Firebase project and platform-specific settings.

5. Run the application:

```bash
flutter run
```

## 🔧 Development

PlantPal is being developed as a personal software engineering project.

The application is designed with a modular structure, separating UI screens, data models, and service logic to support maintainability and future improvements.

## 📌 Future Improvements

- Expand automated plant health analysis.
- Improve sensor data visualization and monitoring.
- Add push notifications and care reminders.
- Extend support for multiple IoT sensors.
- Improve user experience and application performance.

## 👩‍💻 Author

**PlantPal** — Personal project developed by the repository owner.

[GitHub Profile](https://github.com/yantaarr)

---

*Built with Flutter, Dart, Firebase, and ESP32.*