const fs = require('fs');
const path = require('path');

function extractJpegs(pdfPath, outDir) {
  if (!fs.existsSync(outDir)) {
    fs.mkdirSync(outDir, { recursive: true });
  }

  const buf = fs.readFileSync(pdfPath);
  let count = 0;
  let pos = 0;

  while (pos < buf.length - 3) {
    // Look for JPEG SOI marker: FF D8 FF
    if (buf[pos] === 0xff && buf[pos + 1] === 0xd8 && buf[pos + 2] === 0xff) {
      const start = pos;
      pos += 3;
      // Look for JPEG EOI marker: FF D9
      while (pos < buf.length - 1) {
        if (buf[pos] === 0xff && buf[pos + 1] === 0xd9) {
          const end = pos + 2;
          const jpegBuf = buf.subarray(start, end);
          // Only save images larger than 5KB (skip tiny icons)
          if (jpegBuf.length > 5000) {
            count++;
            const outPath = path.join(outDir, `img_${count.toString().padStart(2, '0')}.jpg`);
            fs.writeFileSync(outPath, jpegBuf);
            console.log(`Extracted ${outPath} (${jpegBuf.length} bytes)`);
          }
          pos = end;
          break;
        }
        pos++;
      }
    } else {
      pos++;
    }
  }
  console.log(`Total extracted from ${path.basename(pdfPath)}: ${count} images.`);
}

const userUpDir = path.join(process.env.USERPROFILE, '.gemini', 'antigravity', 'brain', '0ecfb999-7bca-4d8f-bd0b-487fe126933f', '.user_uploaded');
const lvl2Pdf = path.join(userUpDir, 'media_1795302353462_313be6ee.pdf');
const lvl3Pdf = path.join(userUpDir, 'media_1795302738940_b89e19a0.pdf');

console.log('Extracting Level 2 images...');
extractJpegs(lvl2Pdf, path.join(__dirname, '..', 'assets', 'phonics', 'lvl2_raw'));

console.log('Extracting Level 3 images...');
extractJpegs(lvl3Pdf, path.join(__dirname, '..', 'assets', 'phonics', 'lvl3_raw'));
