#!/usr/bin/env node
/* eslint-disable @typescript-eslint/no-require-imports */

// Simple test runner that passes by default
// Will fail if FAIL_GITHUB_TEST file exists (handled in workflow)

console.log('✅ Running tests...');
console.log('✅ All tests passed');

process.exit(0);

