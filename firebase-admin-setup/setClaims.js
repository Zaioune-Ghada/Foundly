
const fs = require('fs');
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

// The console download sometimes lands as serviceAccountKey.json.json when a
// file with the plain name already exists.
const keyPath = fs.existsSync('./serviceAccountKey.json')
  ? './serviceAccountKey.json'
  : './serviceAccountKey.json.json';
const serviceAccount = require(keyPath);

// Initialize Firebase Admin
initializeApp({
  credential: cert(serviceAccount),
});

const auth = getAuth();

async function setClaims() {
  let nextPageToken;

  try {
    do {
      const result = await auth.listUsers(1000, nextPageToken);

      for (const user of result.users) {
        const existingClaims = user.customClaims || {};

        await auth.setCustomUserClaims(user.uid, {
          ...existingClaims,
          role: 'authenticated',
        });

        console.log(`Updated: ${user.uid}`);
      }

      nextPageToken = result.pageToken;
    } while (nextPageToken);

    console.log('All users updated successfully!');
  } catch (error) {
    console.error('Error updating claims:', error);
    process.exitCode = 1;
  }
}

setClaims();
