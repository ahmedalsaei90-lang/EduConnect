#!/usr/bin/env node

/**
 * Post-install script
 * Runs after npm install to set up the project
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

console.log('📦 Running post-install setup...');

// Check Node version
const nodeVersion = process.version;
const requiredVersion = '18.0.0';

const [nodeMajor] = nodeVersion.slice(1).split('.');
const [requiredMajor] = requiredVersion.split('.');

if (parseInt(nodeMajor) < parseInt(requiredMajor)) {
  console.error(`❌ Error: Node.js ${requiredVersion} or higher is required.`);
  console.error(`   You are using Node.js ${nodeVersion}`);
  process.exit(1);
}

console.log('✅ Node.js version check passed');

// Check for .env.local file
const envLocalPath = path.join(__dirname, '..', '.env.local');
const envExamplePath = path.join(__dirname, '..', '.env.example');

if (!fs.existsSync(envLocalPath)) {
  console.log('⚠️  Warning: .env.local file not found');
  console.log('   Creating .env.local from .env.example...');

  if (fs.existsSync(envExamplePath)) {
    fs.copyFileSync(envExamplePath, envLocalPath);
    console.log('✅ Created .env.local - Please update with your credentials');
  } else {
    console.log('❌ Error: .env.example not found');
  }
} else {
  console.log('✅ .env.local file exists');
}

console.log('\n📚 Next steps:');
console.log('1. Update .env.local with your Supabase credentials');
console.log('2. Run npm run dev to start the development server');
console.log('3. Visit http://localhost:3000 to see the app\n');

console.log('✨ Setup complete!\n');
