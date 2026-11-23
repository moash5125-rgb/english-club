const fs = require('fs');
const zlib = require('zlib');
const path = require('path');

const userUpDir = path.join(process.env.USERPROFILE, '.gemini', 'antigravity', 'brain', '0ecfb999-7bca-4d8f-bd0b-487fe126933f', '.user_uploaded');
const lvl2Pdf = path.join(userUpDir, 'media_1795302353462_313be6ee.pdf');
const content = fs.readFileSync(lvl2Pdf);

console.log('PDF Length:', content.length);
// Find all occurrences of /Subtype /Image
let str = content.toString('binary');
let idx = 0;
let imageCount = 0;

while ((idx = str.indexOf('/Subtype /Image', idx)) !== -1) {
  imageCount++;
  // Find start of obj
  const objStart = str.lastIndexOf('obj', idx);
  // Find endobj
  const objEnd = str.indexOf('endobj', idx);
  const header = str.substring(objStart - 20, idx + 100);
  console.log(`Image ${imageCount} near ${idx}: ${header.replace(/[\r\n]+/g, ' ')}`);
  idx += 15;
}
console.log('Total /Subtype /Image found:', imageCount);
