const functions = require('firebase-functions');
const admin = require('firebase-admin');
const fs = require('fs');
const OpenAI = require('openai');
const PDFDocument = require('pdfkit');
const { Storage } = require('@google-cloud/storage');

admin.initializeApp();

// lazy OpenAI client; only created when key present
let openai = null;
(function initOpenAI() {
  try {
    const key = functions.config().openai?.key || process.env.OPENAI_API_KEY;
    if (key) {
      openai = new OpenAI({ apiKey: key });
    }
  } catch (err) {
    console.warn('OpenAI client initialization failed:', err.message);
    openai = null;
  }
})();

// utility to call OpenAI with a system prompt
async function classifyText(text) {
  if (!openai) {
    throw new Error('OpenAI client not configured');
  }
  const prompt = `You are a moderation assistant. Analyze the following text and return a JSON object with keys 'type' and 'score'. 'type' should be one of ['none', 'harassment', 'threat', 'hate_speech', 'other'] and 'score' should be a float between 0 and 1 representing confidence.
Text: "${text.replace(/"/g, '\\"')}"`;
  const resp = await openai.chat.completions.create({
    model: 'gpt-3.5-turbo',
    messages: [
      { role: 'system', content: 'You classify text for harassment.' },
      { role: 'user', content: prompt },
    ],
    max_tokens: 60,
  });
  const content = resp.choices[0].message.content.trim();
  try {
    return JSON.parse(content);
  } catch (e) {
    // if parsing fails, return fallback
    return { type: 'unknown', score: 0 };
  }
}

exports.detectHarassment = functions.https.onCall(async (data, context) => {
  const { text } = data;
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be signed in');
  }
  if (typeof text !== 'string' || text.length === 0) {
    throw new functions.https.HttpsError('invalid-argument', 'Text must be a non-empty string');
  }

  const classification = await classifyText(text);
  return classification;
});

exports.suggestLaw = functions.https.onCall(async (data, context) => {
  const { incidentId } = data;
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be signed in');
  }
  if (!incidentId) {
    throw new functions.https.HttpsError('invalid-argument', 'incidentId is required');
  }

  const doc = await admin.firestore().collection('incidents').doc(incidentId).get();
  if (!doc.exists) {
    throw new functions.https.HttpsError('not-found', 'Incident not found');
  }
  const text = doc.data().description || '';

  // Ask the AI for applicable laws
  if (!openai) {
    throw new functions.https.HttpsError('failed-precondition', 'AI service not configured');
  }

  const prompt = `Given the incident description below, suggest a list of relevant laws or legal provisions that may apply. Return a JSON array of strings.
Description: "${text.replace(/"/g, '\\"')}"`;
  const resp = await openai.chat.completions.create({
    model: 'gpt-3.5-turbo',
    messages: [
      { role: 'system', content: 'You are a legal assistant.' },
      { role: 'user', content: prompt },
    ],
    max_tokens: 200,
  });
  let suggestions = [];
  try {
    suggestions = JSON.parse(resp.choices[0].message.content.trim());
  } catch (e) {
    suggestions = [];
  }

  return { suggestions };
});

exports.getLegalTemplates = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be signed in');
  }
  const raw = fs.readFileSync('templates.json', 'utf8');
  return JSON.parse(raw);
});

exports.generateReport = functions.https.onCall(async (data, context) => {
  const { incidentId } = data;
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be signed in');
  }
  if (!incidentId) {
    throw new functions.https.HttpsError('invalid-argument', 'incidentId is required');
  }

  const db = admin.firestore();
  const doc = await db.collection('incidents').doc(incidentId).get();
  if (!doc.exists) {
    throw new functions.https.HttpsError('not-found', 'Incident not found');
  }
  const incident = doc.data();

  // create PDF in memory
  const docPdf = new PDFDocument();
  const buffers = [];
  docPdf.on('data', (chunk) => buffers.push(chunk));

  const pdfBuffer = await new Promise((resolve, reject) => {
    docPdf.on('end', () => resolve(Buffer.concat(buffers)));
    docPdf.on('error', reject);

    docPdf.fontSize(20).text('Incident Report', { align: 'center' });
    docPdf.moveDown();
    docPdf.fontSize(14).text(`Description: ${incident.description || ''}`);
    docPdf.moveDown();
    docPdf.text(`Logged by: ${incident.ownerId}`);
    docPdf.text(`Timestamp: ${incident.timestamp?.toDate?.() || ''}`);
    // TODO: include attachments or additional fields

    docPdf.end();
  });

  const bucket = admin.storage().bucket();
  const filePath = `reports/${incidentId}.pdf`;
  const file = bucket.file(filePath);
  await file.save(pdfBuffer, { contentType: 'application/pdf' });
  const [url] = await file.getSignedUrl({ action: 'read', expires: '03-01-2500' });
  return { url };
});
