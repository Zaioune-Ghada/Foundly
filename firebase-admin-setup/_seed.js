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
const toFs = (v) => {
  if (v === null) return { nullValue: null };
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (v && v.__ts) return { timestampValue: v.__ts };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(toFs) } };
  if (typeof v === 'object') return { mapValue: { fields: Object.fromEntries(Object.entries(v).map(([k,x])=>[k,toFs(x)])) } };
  return { nullValue: null };
};
(async () => {
  const t = await token();
  const owner = 'C2rq6oP4EnXQVII5Kg3PtX7mTOe2';
  const tagId = 'TAG-HISTORY';
  const now = new Date().toISOString();
  const tagFields = {
    tagId, ownerId: owner, itemName: 'History test', category: 'phones', status: 'protected',
    allowLocation: true, showFirstName: true, messageToFinder: null, photoUrl: null,
    lastScanAt: { __ts: now }, lastScanPlace: 'Location shared', createdAt: { __ts: now }, updatedAt: { __ts: now },
  };
  const r1 = await fetch('https://firestore.googleapis.com/v1/projects/foundly-mobile/databases/(default)/documents/tags/TAG-HISTORY', {
    method: 'PATCH', headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: Object.fromEntries(Object.entries(tagFields).map(([k,v])=>[k,toFs(v)])) })
  });
  console.log('tag', r1.status, await r1.text());
  for (let i=0;i<3;i++) {
    const at = new Date(Date.now() - i*3600*1000).toISOString();
    const fields = { tagId, ownerId: owner, finderId: 'ANON'+i, finderAnonymous: true, platform: i===0?'Chrome · Windows':'Chrome · Android', browser:'Chrome', os: i===0?'Windows':'Android', screen:'1536×864', language:'en-US', timezone:'CET', hasLocation:false, createdAt:{__ts:at} };
    const r = await fetch('https://firestore.googleapis.com/v1/projects/foundly-mobile/databases/(default)/documents/scans', {
      method:'POST', headers: { Authorization:'Bearer '+t, 'Content-Type':'application/json' },
      body: JSON.stringify({ fields: Object.fromEntries(Object.entries(fields).map(([k,v])=>[k,toFs(v)])) })
    });
    console.log('scan', r.status);
  }
})();
