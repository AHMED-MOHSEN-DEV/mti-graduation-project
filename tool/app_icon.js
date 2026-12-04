// أيقونة التطبيق من حروف MTI (assets/images/mti-mark.png) بهوية "دفتر": ورق فاتح، والحروف في النص،
// وزاويتين مقصوصتين بلون الحبر (أول البداية وآخر النهاية في العربي). اللوجو صغير (159x99) وألوانه مسطحة،
// فبيتكبّر بقص الحواف (threshold) وتلوين كل نقطة بأقرب لون من ألوانه، مع supersampling للنعومة.
// التشغيل من فولدر المشروع:  node tool/app_icon.js
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

function decode(file) {
  const b = fs.readFileSync(file);
  let p = 8, w, h, bd, ct;
  const idat = [];
  while (p < b.length) {
    const len = b.readUInt32BE(p), type = b.toString('ascii', p + 4, p + 8), d = b.subarray(p + 8, p + 8 + len);
    if (type === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); bd = d[8]; ct = d[9]; }
    if (type === 'IDAT') idat.push(d);
    p += 12 + len;
  }
  if (bd !== 8 || ct !== 6) throw new Error('only RGBA8 PNGs');
  const raw = zlib.inflateSync(Buffer.concat(idat)), stride = w * 4, px = Buffer.alloc(h * stride);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)];
    for (let x = 0; x < stride; x++) {
      const a = x >= 4 ? px[y * stride + x - 4] : 0, up = y ? px[(y - 1) * stride + x] : 0;
      const c = y && x >= 4 ? px[(y - 1) * stride + x - 4] : 0;
      let v = raw[y * (stride + 1) + 1 + x];
      if (f === 1) v += a; else if (f === 2) v += up; else if (f === 3) v += (a + up) >> 1;
      else if (f === 4) { const q = a + up - c, pa = Math.abs(q - a), pb = Math.abs(q - up), pc = Math.abs(q - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? up : c; }
      px[y * stride + x] = v & 255;
    }
  }
  return { w, h, px };
}

const crcTable = Array.from({ length: 256 }, (_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c >>> 0; });
const crc = (buf) => { let c = 0xffffffff; for (const x of buf) c = crcTable[(c ^ x) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
function chunk(type, data) {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type), data]);
  const c = Buffer.alloc(4); c.writeUInt32BE(crc(td));
  return Buffer.concat([len, td, c]);
}
function encode({ w, h, px }) {
  const raw = Buffer.alloc(h * (w * 4 + 1));
  for (let y = 0; y < h; y++) px.copy(raw, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
  const ih = Buffer.alloc(13); ih.writeUInt32BE(w, 0); ih.writeUInt32BE(h, 4); ih[8] = 8; ih[9] = 6;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ih), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

const root = path.resolve(__dirname, '..');
const mark = decode(path.join(root, 'assets/images/mti-mark.png'));
const paper = [255, 252, 244];       // BrandPalette.light.paperRaised
const ink = [27, 58, 107];           // BrandPalette.light.ink
const logoColors = [[53, 95, 170], [235, 115, 13]]; // أزرق وبرتقالي اللوجو

// اللوجو بـ bilinear على الألوان المضروبة في الشفافية
function sample(u, v) {
  const x = Math.min(Math.max(u - 0.5, 0), mark.w - 1), y = Math.min(Math.max(v - 0.5, 0), mark.h - 1);
  const x0 = Math.floor(x), y0 = Math.floor(y), x1 = Math.min(x0 + 1, mark.w - 1), y1 = Math.min(y0 + 1, mark.h - 1);
  const fx = x - x0, fy = y - y0, out = [0, 0, 0, 0];
  for (const [xx, yy, wgt] of [[x0, y0, (1 - fx) * (1 - fy)], [x1, y0, fx * (1 - fy)], [x0, y1, (1 - fx) * fy], [x1, y1, fx * fy]]) {
    const i = (yy * mark.w + xx) * 4, a = mark.px[i + 3] / 255;
    out[0] += mark.px[i] * a * wgt; out[1] += mark.px[i + 1] * a * wgt; out[2] += mark.px[i + 2] * a * wgt; out[3] += a * wgt;
  }
  return out;
}

function render(size, { markWidth = 0.7, corners = true } = {}) {
  const ss = size >= 128 ? 3 : 5;
  const px = Buffer.alloc(size * size * 4);
  const mw = size * markWidth, mh = mw * mark.h / mark.w;
  const mx = (size - mw) / 2, my = (size - mh) / 2;
  const scale = mw / mark.w;                       // كام بكسل لكل نقطة من اللوجو
  const sharp = Math.max(1, scale);                 // قد إيه الحافة بتتقص
  const cut = size * 0.16;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const acc = [0, 0, 0];
      for (let sy = 0; sy < ss; sy++) {
        for (let sx = 0; sx < ss; sx++) {
          const fx = x + (sx + 0.5) / ss, fy = y + (sy + 0.5) / ss;
          let c = paper;
          if (corners && (fx > size - cut + fy || fx + (size - fy) < cut)) c = ink;
          else if (fx >= mx && fx < mx + mw && fy >= my && fy < my + mh) {
            const s = sample((fx - mx) / scale, (fy - my) / scale);
            const a = Math.min(1, Math.max(0, (s[3] - 0.5) * sharp + 0.5));
            if (a > 0 && s[3] > 0) {
              const col = [s[0] / s[3], s[1] / s[3], s[2] / s[3]];
              let best = logoColors[0], bd = Infinity;
              for (const lc of logoColors) { const d = (lc[0] - col[0]) ** 2 + (lc[1] - col[1]) ** 2 + (lc[2] - col[2]) ** 2; if (d < bd) { bd = d; best = lc; } }
              c = [0, 1, 2].map((k) => best[k] * a + paper[k] * (1 - a));
            }
          }
          acc[0] += c[0]; acc[1] += c[1]; acc[2] += c[2];
        }
      }
      const i = (y * size + x) * 4, n = ss * ss;
      px[i] = Math.round(acc[0] / n); px[i + 1] = Math.round(acc[1] / n); px[i + 2] = Math.round(acc[2] / n); px[i + 3] = 255;
    }
  }
  return encode({ w: size, h: size, px });
}

function write(rel, bytes) {
  const file = path.join(root, rel);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, bytes);
  console.log(rel);
}

// المصدر الكبير (للعرض والمتاجر)
write('assets/images/app-icon.png', render(1024));

// Android
for (const [dir, s] of [['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]]) {
  write(`android/app/src/main/res/mipmap-${dir}/ic_launcher.png`, render(s));
}

// iOS (نفس أسماء ملفات Flutter)
const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const f of fs.readdirSync(path.join(root, iosDir))) {
  const m = /^Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$/.exec(f);
  if (m) write(`${iosDir}/${f}`, render(Math.round(parseFloat(m[1]) * Number(m[2]))));
}

// Windows: ico فيه أكتر من مقاس (PNG جوه كل entry)
const icoSizes = [16, 24, 32, 48, 64, 128, 256];
const images = icoSizes.map((s) => render(s, { markWidth: s <= 32 ? 0.86 : 0.74, corners: s > 24 }));
const header = Buffer.alloc(6); header.writeUInt16LE(0, 0); header.writeUInt16LE(1, 2); header.writeUInt16LE(icoSizes.length, 4);
let offset = 6 + 16 * icoSizes.length;
const entries = icoSizes.map((s, i) => {
  const e = Buffer.alloc(16);
  e[0] = s === 256 ? 0 : s; e[1] = s === 256 ? 0 : s; e.writeUInt16LE(1, 4); e.writeUInt16LE(32, 6);
  e.writeUInt32LE(images[i].length, 8); e.writeUInt32LE(offset, 12);
  offset += images[i].length;
  return e;
});
write('windows/runner/resources/app_icon.ico', Buffer.concat([header, ...entries, ...images]));
