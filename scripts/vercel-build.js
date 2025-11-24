#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const failFile = path.join(process.cwd(), 'FAIL_VERCEL');

if (fs.existsSync(failFile)) {
  console.error('❌ FAIL_VERCEL file exists - triggering build failure');
  process.exit(1);
}

console.log('✅ FAIL_VERCEL file not found - build will proceed');
process.exit(0);
