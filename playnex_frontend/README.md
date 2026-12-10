# PLAYNEX – Gaming Zone Booking System

**Developed by:** Utshav Neupane

## 1. Project Overview

Playnex is a mobile application designed for gaming zone booking and management. It allows gamers to reserve gaming seats, browse games, participate in tournaments, make payments and manage their bookings. Staff and owners can manage gaming devices, sessions, bookings and other administrative operations.

## 2. Technologies Used

- Frontend: Flutter and Dart
- Backend: Node.js and Express.js
- Database: PostgreSQL
- ORM: Prisma
- Authentication: JSON Web Token (JWT)
- Development Tools: Android Studio, Visual Studio Code and Postman

## 3. Software Requirements

- Android Studio
- Flutter SDK
- Node.js and npm
- PostgreSQL
- Android Emulator or physical Android smartphone
- Internet or local Wi-Fi connection

## 4. Backend Setup

Open the Playnex_Backend folder in Visual Studio Code or a terminal.

Install the required dependencies:

```
npm install
```

Create a PostgreSQL database named:

```
playnex
```

Configure the `.env` file with your PostgreSQL credentials and other required environment variables. Refer to `.env.example`, if provided.

Example:

```
DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/playnex?schema=public"
PORT=8080
JWT_SECRET=YOUR_RANDOM_SECRET_KEY
```

Replace YOUR_PASSWORD with your PostgreSQL password and configure the remaining environment variables required by the backend.

Generate the Prisma client:

```
npx prisma generate
```

Apply the database migrations:

```
npx prisma migrate deploy
```

If a database backup is provided, follow the accompanying restoration instructions to restore the sample data.

Start the backend server:

```
npm run dev
```

The backend must remain running throughout the application testing process.

## 5. Find Your Computer's IP Address

The Playnex application communicates with a locally running backend server. Therefore, the evaluator must configure the application using their own computer's IPv4 address when testing on a physical Android device.

On Windows:

1. Open Command Prompt.
2. Enter the following command:

```
ipconfig
```

3. Find the Wireless LAN adapter Wi-Fi or active Ethernet adapter.
4. Locate the IPv4 Address.

Example:

```
IPv4 Address: 192.168.1.105
```

This IP address is only an example. Please use the actual IPv4 address displayed on your computer.

## 6. Frontend Configuration

Open the playnex_frontend folder in Android Studio.

Press Ctrl + Shift + F and search for:

```
kApiBase
```

Locate the API configuration and update the defaultValue with your own computer's IPv4 address.

```
const String kApiBase = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.105:8080',
);
```

Replace 192.168.1.105 with your actual IPv4 address.

### For Physical Android Devices

Use your computer's IPv4 address:

```
http://YOUR_COMPUTER_IP:8080
```

Ensure both the computer and Android device are connected to the same Wi-Fi network.

### For Android Studio Emulator

If the backend and emulator are running on the same computer, use:

```
http://10.0.2.2:8080
```

Do not use localhost or 127.0.0.1 on the Android device to access the computer's backend.

## 7. Install Flutter Dependencies

Open the Android Studio terminal and execute:

```
flutter pub get
```

## 8. Build the APK

After updating the IP address:

1. Save all project files.
2. Open the Android Studio main menu.
3. Select Build.
4. Select Flutter.
5. Select Build APK.

Alternatively, execute:

```
flutter build apk --release
```

The generated APK file can be found at:

```
playnex_frontend/build/app/outputs/flutter-apk/app-release.apk
```

Install the newly generated APK on the Android device.

## 9. Application Testing

Ensure the following conditions are satisfied before testing:

- PostgreSQL database is running.
- Node.js backend server is running.
- Correct backend IP address is configured.
- Android device and backend computer are connected to the same network.
- Port 8080 is accessible on the trusted local network.
- Android internet permission and local HTTP configuration are enabled.
- Required gaming devices and test accounts are available in the database.

The application supports the following major features:

- User registration and login
- Role-based access control
- Gaming seat availability
- Individual and squad booking
- Deposit payment
- QR code check-in
- Booking history
- Waitlist management
- In-app notifications
- Game catalogue
- Tournament registration and management
- Gaming session management
- Staff dashboard
- Owner dashboard
- Revenue management
- Profile management
- Password recovery

Payment and password recovery features require their respective gateway and email configurations. Use sandbox payment credentials for testing.

## 10. Troubleshooting

**Network Error:** Verify that the configured IP address is correct and the backend server is running.

**Connection Timeout:** Ensure both devices are connected to the same Wi-Fi network and the firewall permits local connections on port 8080.

**Database Error:** Verify the PostgreSQL service and database credentials in the .env file.

**APK Not Connecting:** Rebuild and reinstall the APK after changing the backend IP address.

**Emulator Connection Error:** Ensure the backend URL is http://10.0.2.2:8080 when using the standard Android Studio emulator on the backend computer.

## 11. Important Note for the Evaluator

The submitted APK contains only the Flutter frontend. The Node.js backend and PostgreSQL database are separate components and must be running for the application to function correctly.

The submitted APK was built using a local backend configuration. Since IP addresses differ between computers and networks, please update the backend IP address in the Flutter source code using your own computer's IPv4 address and rebuild the APK before testing.

For Android Studio emulator testing, use http://10.0.2.2:8080 when the backend is running on the same computer.

This configuration is intended for local development, academic demonstration and project evaluation.

Thank you for evaluating the Playnex Gaming Zone Booking System.
