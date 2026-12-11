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
  const r = await fetch('https://firestore.googleapis.com/v1/projects/foundly-mobile/databases/(default)/documents/scans?pageSize=100', { headers: { Authorization: 'Bearer ' + t } });
  const j = await r.json();
  const docs = (j.documents || []).map(d => { const f=d.fields||{}; return { id:d.name.split('/').pop(), tagId:f.tagId?.stringValue, ownerId:f.ownerId?.stringValue, at:f.createdAt?.timestampValue, platform:f.platform?.stringValue, hasLocation:f.hasLocation?.booleanValue }; });
  const byTag = {};
  for (const d of docs) { (byTag[d.tagId] ||= []).push(d); }
  for (const [tag, list] of Object.entries(byTag)) console.log(tag, '->', list.length, list.map(x=>x.at).join(' | '));
})();
