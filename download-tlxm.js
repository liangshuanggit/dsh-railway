// Download Tianlong Xiaomi exe from the official site's Unicom line into the dsh workspace.
// Only downloads and extracts; never runs the exe.
const fs = require('fs');
const crypto = require('crypto');
const zlib = require('zlib');
const path = require('path');

(async () => {
  const base = 'https://www.a.tlfz123.com:6655';
  const headers = { 'User-Agent': 'Mozilla/5.0' };
  const files = await (await fetch(base + '/api.php?action=files', { headers })).json();
  const item = files.filter((x) => !x.archived && !x.fileDeleted).pop();
  if (!item) throw new Error('no downloadable file listed');
  const res = await fetch(base + '/api.php?action=download&id=' + encodeURIComponent(item.id), { headers });
  if (!res.ok) throw new Error('download failed: ' + res.status);
  const buf = Buffer.from(await res.arrayBuffer());
  const decoder = new TextDecoder('gbk');
  let off = 0;
  let found = null;
  while (off + 30 <= buf.length && buf.readUInt32LE(off) === 0x04034b50) {
    const method = buf.readUInt16LE(off + 8);
    const csize = buf.readUInt32LE(off + 18);
    const nlen = buf.readUInt16LE(off + 26);
    const elen = buf.readUInt16LE(off + 28);
    const name = decoder.decode(buf.subarray(off + 30, off + 30 + nlen));
    const start = off + 30 + nlen + elen;
    const comp = buf.subarray(start, start + csize);
    if (name.toLowerCase().endsWith('.exe')) {
      const data = method === 8 ? zlib.inflateRawSync(comp) : Buffer.from(comp);
      found = { name: path.basename(name), data };
    }
    off = start + csize;
  }
  if (!found || found.data.length < 1000000) throw new Error('exe not found in package');
  fs.mkdirSync('/app/workspace', { recursive: true });
  fs.writeFileSync('/app/workspace/' + found.name, found.data);
  console.log('workspace file:', found.name, found.data.length,
    crypto.createHash('sha256').update(found.data).digest('hex'));
})().catch((e) => { console.error(e); process.exit(1); });
