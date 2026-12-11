const fs = require('fs');
const crypto = require('crypto');
const sa = JSON.parse(fs.readFileSync('./firebase-admin-setup/serviceAccountKey.json.json', 'utf8'));
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
async function token() {
  const now = Math.floor(Date.now()/1000);
  const header = { alg: 'RS256', typ: 'JWT', kid: sa.private_key_id };
  const claim = { iss: sa.client_email, scope: 'https://www.googleapis.com/auth/datastore', aud: 'https://oauth2.googleapis.com/token', iat: now, exp: now + 3600 };
  const input = b64(header) + '.' + b64(claim);
  const sig = crypto.sign('RSA-SHA256', Buffer.from(input), sa.private_key).toString('base64url');
  const res = await fetch('https://oauth2.googleapis.com/token', { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: input + '.' + sig }) });
  return (await res.json()).access_token;
}
(async () => {
  const t = await token();
  const q = async (path) => (await (await fetch('https://firestore.googleapis.com/v1/projects/foundly-mobile/databases/(default)/documents/' + path, { headers: { Authorization: 'Bearer ' + t } })).json());
  const tags = await q('tags?pageSize=50');
  for (const d of tags.documents || []) { const f=d.fields||{}; console.log('tag', d.name.split('/').pop(), 'owner', f.ownerId?.stringValue, 'name', f.itemName?.stringValue); }
  const scans = await q('scans?pageSize=50');
  for (const d of scans.documents || []) { const f=d.fields||{}; console.log('scan', d.name.split('/').pop(), 'tag', f.tagId?.stringValue, 'owner', f.ownerId?.stringValue, 'finder', f.finderId?.stringValue, 'at', f.createdAt?.timestampValue); }
})();
