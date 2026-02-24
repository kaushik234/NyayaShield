# NyayaShield

NyayaShield is a comprehensive incident reporting platform built with a Flutter frontend and a Firebase backend.  

## Core Features

- User authentication (Firebase Auth)
- Incident logging with text, images, audio, and PDF attachments
- Timeline view of incidents
- PDF report generation
- Legal notice templates
- AI-driven harassment detection and law suggestion (via Cloud Functions calling an external model)
- Dark and light themes with a clean, professional UI
- User-based data isolation and secure file uploads

## Technologies

- Flutter (frontend)
- Firebase Authentication
- Firestore (database)
- Firebase Storage (file uploads)
- Firebase Cloud Functions (AI, PDF generation, law suggestions)

> The following directories contain scaffolding to help jump‑start development.

```text
frontend/              # Flutter project (create with `flutter create`)
backend/               # Firebase configuration & Cloud Functions
  functions/           # Node.js functions
  firestore.rules      # Firestore security rules
  storage.rules        # Storage security rules
```

## Getting Started

1. **Setup Firebase**
   - Create a Firebase project in the console.
   - Enable Authentication, Firestore, Storage, and Cloud Functions.
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) into the Flutter app.
   - Configure Firestore/Storage rules to enforce user-based isolation (see `backend/firestore.rules`, `backend/storage.rules`).

2. **Configure backend**
   - set any required API keys (e.g. OpenAI) with `firebase functions:config:set openai.key="<KEY>"`
   - legal templates are stored in `backend/functions/templates.json` or can be migrated into Firestore.

3. **Initialize Flutter App**
   ```bash
   cd frontend
   flutter create .
   ```
   Replace the generated `lib/main.dart` with your own (see `frontend/lib/main.dart` skeleton).

3. **Install Dependencies**
   - Flutter packages: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `provider` (for state management), `pdf`/`printing` (for PDF generation), etc.
   - Node modules for Cloud Functions: `firebase-admin`, `firebase-functions`, `axios` (for calling AI APIs), etc.

4. **Deploy Backend**
   ```bash
   cd backend/functions
   npm install
   firebase deploy --only functions,firestore:rules,storage:rules
   ```

5. **Run the App**
   ```bash
   cd frontend
   flutter run
   ```

> See individual README files in `frontend/` and `backend/` for more details.

---

This repo is still a skeleton.  Feel free to open issues or start coding the UI, data models, and cloud logic described in the overall project requirements.

---

## Running inside Codespace (Web version)

Since Flutter and the Firebase CLI are not available in the container, a lightweight
web implementation has been added so you can run the entire system here.

### Start the web server

```bash
cd /workspaces/NyayaShield
npm install            # already ran but safe to rerun
node server.js
```

Open the forwarded port (`http://localhost:3000` or the Codespace preview URL).

### Features provided by the web version

- User registration/login with session cookies
- Incident logging (text + file attachments) stored in `db.json`
- Timeline and detail views with improved, responsive UI styling (cards, dark/light toggle)
- File uploads saved under `uploads/{user}` and served statically
- Previews for images/audio/PDF before submission, and inline thumbnails on details
- **AI analysis**: text classification with keyword-based policy violation detection
  and suggested company actions (e.g. harassment, threats, confidentiality).
  Results are saved with each incident and shown on the timeline as a tag.
- PDF report generation via `pdfkit`
- Legal template browser (reads from `backend/functions/templates.json`)

Data persists in the JSON file, so you can restart the server and keep state.

Feel free to modify the web code or convert it to any other framework if you
prefer; it's purely to give you a runnable system without Flutter.
