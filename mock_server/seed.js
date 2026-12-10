// Creates db.json from db.seed.json. `node seed.js` keeps an existing
// database; `node seed.js --reset` puts the seed back.
const fs = require('fs');
const reset = process.argv.includes('--reset');
if (reset || !fs.existsSync('db.json')) {
  fs.copyFileSync('db.seed.json', 'db.json');
  console.log(reset ? 'db.json reset to the seed' : 'db.json created from the seed');
}
