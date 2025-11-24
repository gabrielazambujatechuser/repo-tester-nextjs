#!/bin/bash

# Script to trigger different webhook test scenarios
# Usage: ./scripts/trigger-scenario.sh <scenario>

SCENARIO=$1

case $SCENARIO in
  "vercel-fail")
    echo "🔧 Scenario: Vercel deployment failure"
    touch FAIL_VERCEL
    git add FAIL_VERCEL
    git commit -m "test: trigger Vercel failure"
    git push
    ;;
    
  "vercel-fix")
    echo "🔧 Scenario: Fix Vercel deployment"
    rm -f FAIL_VERCEL
    git add FAIL_VERCEL
    git commit -m "fix: resolve Vercel failure"
    git push
    ;;
    
  "github-fail")
    echo "🔧 Scenario: GitHub Actions failure"
    touch FAIL_GITHUB
    git add FAIL_GITHUB
    git commit -m "test: trigger GitHub Actions failure"
    git push
    ;;
    
  "github-fix")
    echo "🔧 Scenario: Fix GitHub Actions"
    rm -f FAIL_GITHUB
    git add FAIL_GITHUB
    git commit -m "fix: resolve GitHub Actions failure"
    git push
    ;;
    
  "both-fail")
    echo "🔧 Scenario: Both GitHub and Vercel failures"
    touch FAIL_GITHUB FAIL_VERCEL
    git add FAIL_GITHUB FAIL_VERCEL
    git commit -m "test: trigger both GitHub and Vercel failures"
    git push
    ;;
    
  "both-fix")
    echo "🔧 Scenario: Fix both GitHub and Vercel"
    rm -f FAIL_GITHUB FAIL_VERCEL
    git add FAIL_GITHUB FAIL_VERCEL
    git commit -m "fix: resolve both failures"
    git push
    ;;
    
  "clean")
    echo "🧹 Cleaning up all failure triggers"
    rm -f FAIL_GITHUB FAIL_VERCEL
    echo "✅ Cleaned up (no commit made)"
    ;;
    
  *)
    echo "Usage: ./scripts/trigger-scenario.sh <scenario>"
    echo ""
    echo "Available scenarios:"
    echo "  vercel-fail   - Create FAIL_VERCEL file to trigger Vercel failure"
    echo "  vercel-fix    - Remove FAIL_VERCEL file to fix Vercel"
    echo "  github-fail   - Create FAIL_GITHUB file to trigger GitHub Actions failure"
    echo "  github-fix    - Remove FAIL_GITHUB file to fix GitHub Actions"
    echo "  both-fail     - Trigger both GitHub and Vercel failures"
    echo "  both-fix      - Fix both GitHub and Vercel"
    echo "  clean         - Remove all failure trigger files (no commit)"
    echo ""
    echo "Example test sequences:"
    echo "  1. Test Vercel resolution:"
    echo "     ./scripts/trigger-scenario.sh vercel-fail"
    echo "     ./scripts/trigger-scenario.sh vercel-fix"
    echo ""
    echo "  2. Test merged → Vercel resolves:"
    echo "     ./scripts/trigger-scenario.sh both-fail"
    echo "     ./scripts/trigger-scenario.sh vercel-fix"
    echo ""
    echo "  3. Test merged → GitHub resolves:"
    echo "     ./scripts/trigger-scenario.sh both-fail"
    echo "     ./scripts/trigger-scenario.sh github-fix"
    echo ""
    echo "  4. Test both resolve:"
    echo "     ./scripts/trigger-scenario.sh both-fail"
    echo "     ./scripts/trigger-scenario.sh both-fix"
    exit 1
    ;;
esac
