#!/usr/bin/env node

/**
 * Generate placeholder PWA icons
 * Creates simple colored squares as placeholder icons
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const publicDir = path.join(__dirname, '..', 'public');

// Ensure public directory exists
if (!fs.existsSync(publicDir)) {
  fs.mkdirSync(publicDir, { recursive: true });
}

// Create SVG template
const createSVG = (size, text) => `<?xml version="1.0" encoding="UTF-8"?>
<svg width="${size}" height="${size}" viewBox="0 0 ${size} ${size}" xmlns="http://www.w3.org/2000/svg">
  <rect width="${size}" height="${size}" fill="#3b82f6"/>
  <text
    x="50%"
    y="50%"
    dominant-baseline="middle"
    text-anchor="middle"
    font-family="Arial, sans-serif"
    font-size="${size / 3}"
    font-weight="bold"
    fill="white"
  >${text}</text>
</svg>`;

// Generate SVG icons
const icons = [
  { name: 'pwa-64x64.png', size: 64 },
  { name: 'pwa-192x192.png', size: 192 },
  { name: 'pwa-512x512.png', size: 512 },
  { name: 'maskable-icon-512x512.png', size: 512 },
  { name: 'apple-touch-icon.png', size: 180 },
  { name: 'favicon.ico', size: 32 },
];

console.log('🎨 Generating placeholder PWA icons...');

// For now, create SVG files as placeholders
// In production, you would use a proper image generation library
icons.forEach(({ name, size }) => {
  const svgName = name.replace('.png', '.svg').replace('.ico', '.svg');
  const svgPath = path.join(publicDir, svgName);
  const svgContent = createSVG(size, 'EC');

  fs.writeFileSync(svgPath, svgContent);
  console.log(`✅ Created ${svgName}`);
});

// Create a simple HTML favicon
const faviconPath = path.join(publicDir, 'favicon.ico');
const faviconSvg = createSVG(32, 'EC');
fs.writeFileSync(faviconPath, faviconSvg);
console.log('✅ Created favicon.ico');

// Create vite.svg placeholder
const viteSvgPath = path.join(publicDir, 'vite.svg');
const viteSvg = createSVG(128, 'EC');
fs.writeFileSync(viteSvgPath, viteSvg);
console.log('✅ Created vite.svg');

console.log('\n✨ All placeholder icons generated!');
console.log('⚠️  Note: These are SVG placeholders. For production, use proper PNG icons.');
console.log('   You can use tools like https://realfavicongenerator.net/ to generate proper icons.\n');
