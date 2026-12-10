# PLAYNEX – Backend Server

## 1. Overview

Playnex Backend is a RESTful API developed using Node.js, Express.js, PostgreSQL and Prisma ORM. It handles authentication, gaming seat reservations, payments, tournaments, notifications, session management and administrative operations for the Playnex mobile application.

## 2. Technologies Used

- Node.js – Backend runtime environment
- Express.js – REST API framework
- PostgreSQL – Relational database
- Prisma ORM – Database management
- JWT – Authentication and authorization
- bcrypt – Password hashing
- Joi – Input validation
- Helmet – HTTP security
- CORS – Cross-origin resource sharing
- Nodemon – Development server
- Postman – API testing

## 3. Prerequisites

Install the following software before running the backend:

- Node.js and npm
- PostgreSQL
- pgAdmin 4
- Visual Studio Code
- Postman (optional)

## 4. Installation

Open the Playnex_Backend folder in Visual Studio Code.

Open the terminal and install all required dependencies:

```bash
npm install
```

## 5. Database Configuration

Open pgAdmin 4 and connect to your PostgreSQL server.

Create a new database named:

```text
playnex
```

The default PostgreSQL port is 5432.

## 6. Environment Variables

Create a `.env` file inside the Playnex_Backend root directory. Use the provided `.env.example` file as a reference.

Example configuration:

```env
PORT=8080

DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/playnex?schema=public"

JWT_SECRET=YOUR_RANDOM_SECRET_KEY

OWNER_EMAIL=owner@example.com

OWNER_PASSWORD=YOUR_STRONG_PASSWORD
```

Replace YOUR_PASSWORD with your PostgreSQL password.

Configure any additional environment variables required for payment gateways, email services and other backend functionality according to the supplied environment configuration.

Do not publicly share environment variables or secret credentials.

## 7. Prisma Configuration

Generate the Prisma client:

```bash
npx prisma generate
```

Apply the existing database migrations:

```bash
npx prisma migrate deploy
```

To view and manage the database through Prisma Studio, execute:

```bash
npx prisma studio
```

If a PostgreSQL database backup is supplied, restore it according to the accompanying database instructions instead of blindly reapplying database initialization steps.

## 8. Create an Owner Account

Configure the OWNER_EMAIL and OWNER_PASSWORD values in the `.env` file.

Use a strong password containing at least 12 characters.

Run the owner seed script, if available in package.json:

```bash
npm run seed:owner
```

The configured credentials can then be used to access the owner dashboard.

Additional gaming devices and staff accounts can be configured through the application or supported backend APIs.

## 9. Start the Backend Server

Run the following command:

```bash
npm run dev
```

The backend server should be available at:

```text
http://localhost:8080
```

Keep the backend server and PostgreSQL database running while using the mobile application.

## 10. Find Your Computer's IP Address

The Flutter mobile application requires the backend computer's IP address to communicate with the server when using a physical Android device.

On Windows:

1. Open Command Prompt.
2. Execute the following command:

```cmd
ipconfig
```

3. Locate the active Wi-Fi or Ethernet adapter.
4. Find the IPv4 Address.

Example:

```text
IPv4 Address: 192.168.1.105
```

The backend URL would therefore be:

```text
http://192.168.1.105:8080
```

This IP address is an example only. Use your own computer's IPv4 address.

## 11. Connect the Flutter Frontend

Open the playnex_frontend project in Android Studio.

Search for `kApiBase` using Ctrl + Shift + F.

Update the backend configuration:

```dart
const String kApiBase = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.1.105:8080',
);
```

Replace the example IP address with your computer's actual IPv4 address.

For Android Studio emulator testing, use:

```text
http://10.0.2.2:8080
```

For physical Android device testing, both the computer and mobile device must be connected to the same local network.

Ensure that the backend accepts local network connections and that the firewall permits access to port 8080 on the trusted private network.

Rebuild the APK after changing the IP address.

## 12. Backend Architecture

The backend follows a modular architecture that separates application responsibilities.

- `src/config/` – Database and application configuration.
- `src/controllers/` – Handles incoming HTTP requests and responses.
- `src/routes/` – Defines REST API endpoints.
- `src/services/` – Contains application business logic.
- `src/middleware/` – Handles authentication, authorization and request processing.
- `src/utils/` – Contains reusable utility functions.
- `prisma/` – Contains the database schema and migrations.
- `scripts/` – Contains database seeding and maintenance scripts.
- `public/` – Contains publicly served web resources.
- `uploads/` – Stores uploaded images and other media, if configured.
- `server.js` – Backend server entry point.
- `src/app.js` – Express application configuration.
- `package.json` – Project dependencies and scripts.
- `.env` – Environment variables and confidential configuration.

## 13. Main API Modules

| API Endpoint | Description |
|---|---|
| /api/auth | Authentication and account management |
| /api/devices | Gaming device management |
| /api/bookings | Gaming seat reservations |
| /api/pricing | Pricing rule management |
| /api/settings | System configuration |
| /api/sessions | Gaming session management |
| /api/payments | Payment processing |
| /api/waitlist | Waitlist management |
| /api/notifications | In-app notifications |
| /api/games | Game catalogue management |
| /api/tournaments | Tournament management |

## 14. Main Backend Features

- User registration and authentication
- JWT-based authorization
- Gamer, staff and owner roles
- Gaming device management
- Real-time seat availability based on reservation data
- Individual and squad reservations
- Prevention of overlapping bookings
- Booking deposit and expiration management
- QR code check-in
- Gaming session management
- Automatic billing calculation
- Waitlist management
- In-app notifications
- eSewa and Khalti payment integration
- Game catalogue management
- Tournament management
- Password recovery
- Owner and staff administrative operations

## 15. Payment and Email Configuration

Payment gateway functionality requires valid provider credentials.

Use sandbox or test credentials when evaluating eSewa and Khalti payment functionality.

Password recovery requires a correctly configured email service.

These external services may not function until their required environment variables have been configured.

## 16. Troubleshooting

### Database Connection Error

Verify that PostgreSQL is running and the DATABASE_URL contains the correct database name, username, password and port.

### Missing Dependencies

Run:

```bash
npm install
```

### Prisma Client Error

Run:

```bash
npx prisma generate
```

### Missing Database Tables

For a fresh database, run:

```bash
npx prisma migrate deploy
```

### Port 8080 Already in Use

Check which application is using the port:

```cmd
netstat -ano | findstr :8080
```

Resolve the port conflict or configure another available port and update the Flutter backend URL accordingly.

### Mobile Application Connection Error

Verify the following:

- Backend server is running.
- PostgreSQL is running.
- Correct computer IPv4 address is configured.
- Both devices are connected to the same network.
- Firewall permits the required local connection.
- The APK has been rebuilt after changing the IP address.

## 17. Important Note for the Evaluator

The Playnex mobile application depends on the Node.js backend and PostgreSQL database.

The submitted APK does not contain the backend server or database. Both components must be configured and running separately.

Since local IP addresses differ between computers and networks, the evaluator must configure the Flutter application's backend URL using their own computer's IPv4 address and rebuild the APK before testing.

For Android Studio emulator testing, use http://10.0.2.2:8080 when the backend is running on the same computer.

## 18. Developer Information

**Developer:** Utshav Neupane

**Project:** Playnex – Gaming Zone Booking System

**Programme:** BSc (Hons) Software Engineering

**Institution:** PCPS College

Developed for academic purposes.
