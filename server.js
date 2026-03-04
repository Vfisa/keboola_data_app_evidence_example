// server.js — Minimal Express server to serve the Evidence static build
// and satisfy Keboola's POST health-check on /
import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const PORT = process.env.PORT || 3000;
const BUILD_DIR = path.join(__dirname, 'build');

// Serve static files from the Evidence build directory
app.use(express.static(BUILD_DIR));

// Keboola sends POST to / on startup to verify the app is alive.
// Evidence builds produce index.html at the root, so we serve it for both GET and POST.
app.all('*', (req, res) => {
  // Try to serve the exact file first (e.g. /about -> /about.html)
  const filePath = path.join(BUILD_DIR, req.path);
  const htmlPath = filePath.endsWith('.html') ? filePath : filePath + '.html';
  
  // Check for exact file, then .html variant, then fall back to index.html (SPA)
  res.sendFile(htmlPath, (err) => {
    if (err) {
      res.sendFile(path.join(BUILD_DIR, 'index.html'), (err2) => {
        if (err2) {
          res.status(200).send('<h1>Evidence app is starting...</h1>');
        }
      });
    }
  });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Evidence app serving on port ${PORT}`);
});
