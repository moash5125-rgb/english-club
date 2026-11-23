const fs = require('fs');
const path = require('path');

function extractStreams(pdfPath, outPrefix) {
  const buf = fs.readFileSync(pdfPath);
  let str = buf.toString('binary');
  let idx = 0;
  let count = 0;

  while ((idx = str.indexOf('/Subtype /Image', idx)) !== -1) {
    count++;
    // Find 'stream' after idx
    const streamMarker = str.indexOf('stream', idx);
    let streamStart = streamMarker + 6;
    if (buf[streamStart] === 0x0d && buf[streamStart + 1] === 0x0a) {
      streamStart += 2;
    } else if (buf[streamStart] === 0x0a || buf[streamStart] === 0x0d) {
      streamStart += 1;
    }

    const endMarker = str.indexOf('endstream', streamStart);
    let streamEnd = endMarker;
    if (buf[streamEnd - 1] === 0x0a) streamEnd--;
    if (buf[streamEnd - 1] === 0x0d) streamEnd--;

    const imgBuf = buf.subarray(streamStart, streamEnd);
    const outPath = `${outPrefix}_strip_${count}.jpg`;
    fs.writeFileSync(outPath, imgBuf);
    console.log(`Saved ${outPath} (${imgBuf.length} bytes, starts with: ${imgBuf[0].toString(16)} ${imgBuf[1].toString(16)})`);

    idx = endMarker + 9;
  }
}

const userUpDir = path.join(process.env.USERPROFILE, '.gemini', 'antigravity', 'brain', '0ecfb999-7bca-4d8f-bd0b-487fe126933f', '.user_uploaded');
const p1 = path.join(userUpDir, 'media_1795348319516_c02609cb.pdf');
const p2 = path.join(userUpDir, 'media_1795348321827_c6fa8103.pdf');

const outDir = path.join(__dirname, '..', 'assets', 'phonics');
console.log('Extracting from p1...');
extractStreams(p1, path.join(outDir, 'p1'));

console.log('Extracting from p2...');
extractStreams(p2, path.join(outDir, 'p2'));
