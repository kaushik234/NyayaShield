# Backend (Firebase)

This directory holds Firebase configuration files and Cloud Functions logic.

## Firestore Rules (`firestore.rules`)

The rules enforce that each user may only read and write their own incidents and profiles. See the example below.

## Storage Rules (`storage.rules`)

Files must be uploaded under a path containing the user UID. Only authenticated users can access their own stored objects.

## Cloud Functions

Use Node.js functions to implement:

- Harassment detection (call an AI service such as OpenAI or Google Cloud Vision/Text API)
- Law suggestion based on the incident content
- PDF report generation (e.g. with `pdfkit` or `pdf-lib`)

### Configuration & environment

Sensitive API keys or options should be set using `firebase functions:config:set`:

```bash
# example for OpenAI
firebase functions:config:set openai.key="<YOUR_OPENAI_API_KEY>"
```

Access them in code with `functions.config().openai.key`.

> Deploy with `firebase deploy --only functions,firestore:rules,storage:rules`.
