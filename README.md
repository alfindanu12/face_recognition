# 🔐 Face Recognition System – End-to-End

**Stack:** Flutter (Android/iOS) · Python FastAPI · MySQL · OpenCV · face_recognition

---

## 📁 Project Structure

```
face_recognition_system/
├── backend/
│   ├── main.py              # FastAPI app + all endpoints
│   ├── database.py          # SQLAlchemy engine & session
│   ├── models.py            # ORM models: User, FaceEncoding
│   ├── requirements.txt     # Python dependencies
│   ├── init_db.sql          # MySQL database setup script
│   └── .env.example         # Environment variable template
│
└── flutter_app/
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── models/
        │   └── api_models.dart        # Request/response DTOs
        ├── services/
        │   └── api_service.dart       # Dio HTTP client
        ├── screens/
        │   ├── home_screen.dart       # Main menu
        │   ├── register_screen.dart   # Face registration
        │   ├── recognize_screen.dart  # Face recognition/login
        │   ├── result_screen.dart     # Result + confidence
        │   └── users_screen.dart      # User management
        └── widgets/
            └── face_frame_widget.dart # Reusable camera widget
```

---

## ⚙️ Backend Setup (Python FastAPI)

### Prerequisites
- Python 3.10+
- MySQL 8.0+
- `cmake` and C/C++ build tools (required by `dlib` / `face_recognition`)

### 1. Install System Dependencies

**macOS:**
```bash
brew install cmake mysql pkg-config
```

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install -y cmake build-essential python3-dev \
    libmysqlclient-dev libboost-all-dev
```

**Windows:**
- Install [CMake](https://cmake.org/download/)
- Install [Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/)
- Install [MySQL Connector/C](https://dev.mysql.com/downloads/connector/c/)

### 2. Set Up MySQL Database

```bash
mysql -u root -p < backend/init_db.sql
```

Or manually:
```sql
CREATE DATABASE face_recognition_db CHARACTER SET utf8mb4;
```

### 3. Configure Environment

```bash
cd backend
cp .env.example .env
```

Edit `.env`:
```
DB_USER=root
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=3306
DB_NAME=face_recognition_db
```

### 4. Create Virtual Environment & Install Packages

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate

pip install --upgrade pip
pip install -r requirements.txt
```

> ⚠️ Installing `dlib` (dependency of `face_recognition`) can take 5–15 minutes on first install.

### 5. Run the Backend

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

Visit: **http://localhost:8000/docs** for interactive Swagger UI

---

## 📱 Flutter Setup

### Prerequisites
- Flutter SDK 3.19+
- Android Studio / Xcode
- Physical device or emulator

### 1. Install Dependencies

```bash
cd flutter_app
flutter pub get
```

### 2. Configure API Base URL

Prefer passing the backend URL at build time:
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Use these values as a guide:
- Android emulator: `http://10.0.2.2:8000`
- Physical Android device: `http://192.168.x.x:8000`
- iOS simulator: `http://localhost:8000`

If you do not pass `API_BASE_URL`, the app falls back to a platform default.

### 3. Android Permissions

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

For Android 9+ (Pie), keep `android:usesCleartextTraffic="true"` on the `<application>` tag.

### 4. iOS Permissions

Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera needed for face recognition</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library for face registration</string>
```

### 5. Run the App

```bash
flutter run
```

---

## 🔌 API Reference

### Base URL
```
http://localhost:8000
```

### `GET /health`
Check if the API is alive.

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2024-01-15T10:30:00"
}
```

---

### `POST /register`
Register a new user with their face.

**Request:** `multipart/form-data`
| Field   | Type   | Required | Description              |
|---------|--------|----------|--------------------------|
| `name`  | string | ✅        | Full name of the user     |
| `email` | string | ✅        | Unique email address      |
| `image` | file   | ✅        | Face photo (JPEG or PNG)  |

**Success Response (200):**
```json
{
  "status": "success",
  "message": "Face registered successfully for Budi Santoso.",
  "user_id": 1,
  "name": "Budi Santoso"
}
```

**Error Responses:**
```json
// 422 – No face in photo
{ "detail": "No face detected in the image." }

// 409 – Email already exists
{ "detail": "Email 'budi@email.com' is already registered (user_id=1)." }
```

---

### `POST /recognize`
Identify a face against all registered users.

**Request:** `multipart/form-data`
| Field   | Type | Required | Description             |
|---------|------|----------|-------------------------|
| `image` | file | ✅        | Face photo to identify  |

**Success – Face Recognized (200):**
```json
{
  "status": "success",
  "recognized": true,
  "user_id": 1,
  "name": "Budi Santoso",
  "email": "budi@email.com",
  "confidence": 0.912,
  "message": "Face recognized as Budi Santoso with 91.2% confidence."
}
```

**Success – Face Not Recognized (200):**
```json
{
  "status": "success",
  "recognized": false,
  "confidence": 0.38,
  "message": "Face not recognized. No match found above the confidence threshold."
}
```

---

### `GET /users`
List all registered users.

**Response:**
```json
{
  "total": 2,
  "users": [
    {
      "id": 1,
      "name": "Budi Santoso",
      "email": "budi@email.com",
      "created_at": "2024-01-15T10:00:00"
    }
  ]
}
```

---

### `DELETE /users/{user_id}`
Delete a user and their face data.

**Response:**
```json
{ "status": "success", "message": "User 1 deleted." }
```

---

## 🗄️ Database Schema

```sql
-- users
CREATE TABLE users (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- face_encodings (128-d float vector stored as JSON)
CREATE TABLE face_encodings (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    user_id    INT NOT NULL,
    encoding   LONGTEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## 🧠 How the AI Works

```
Flutter Camera
     │
     ▼ JPEG file (multipart/form-data)
FastAPI /register or /recognize
     │
     ▼ cv2.imdecode → RGB array
face_recognition.face_locations()   ← HOG detector finds face bounding boxes
     │
     ▼
face_recognition.face_encodings()   ← ResNet extracts 128-d embedding
     │
     ▼ (register)               (recognize)
  Store JSON               Load all encodings from MySQL
  in MySQL                 face_recognition.face_distance()
                           Find minimum L2 distance
                           If distance ≤ 0.55 → match found
                           confidence = 1.0 - distance
```

---

## 🛠️ Troubleshooting

| Problem | Solution |
|---------|----------|
| `dlib` install fails | Install cmake + build tools (see Setup step 1) |
| `No face detected` | Improve lighting, face the camera directly |
| `Cannot reach server` | Set `API_BASE_URL` to your machine's LAN IP and make sure the backend is running |
| MySQL connection error | Check `.env` credentials and MySQL is running |
| Android cleartext error | Add `android:usesCleartextTraffic="true"` to manifest |

---

## 📝 cURL Examples

**Register:**
```bash
curl -X POST http://localhost:8000/register \
  -F "name=Budi Santoso" \
  -F "email=budi@email.com" \
  -F "image=@/path/to/photo.jpg"
```

**Recognize:**
```bash
curl -X POST http://localhost:8000/recognize \
  -F "image=@/path/to/photo.jpg"
```
