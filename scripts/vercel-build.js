#!/usr/bin/env node

import { existsSync } from 'fs';
import { join } from 'path';

const failFile = join(process.cwd(), 'FAIL_VERCEL');

if (existsSync(failFile)) {
  console.error('❌ FAIL_VERCEL file exists - triggering build failure');
  process.exit(1);
}

console.log('✅ FAIL_VERCEL file not found - build will proceed');
process.exit(0);
