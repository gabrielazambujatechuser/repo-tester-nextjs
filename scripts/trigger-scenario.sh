#!/bin/bash

# Script to trigger different webhook test scenarios
# Usage: ./scripts/trigger-scenario.sh <scenario> [branch-name]

SCENARIO=$1
BRANCH_NAME=$2

# If branch name is provided, create/switch to that branch
if [ -n "$BRANCH_NAME" ]; then
  CURRENT_BRANCH=$(git branch --show-current)
  
  # Check if branch exists
  if git show-ref --verify --quiet refs/heads/$BRANCH_NAME; then
    echo "📌 Switching to existing branch: $BRANCH_NAME"
    git checkout $BRANCH_NAME
  else
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b $BRANCH_NAME
  fi
fi

case $SCENARIO in
  "vercel-fail")
    echo "🔧 Scenario: Vercel deployment failure"
    touch FAIL_VERCEL
    git add FAIL_VERCEL
    git commit -m "test: trigger Vercel failure"
    if [ -n "$BRANCH_NAME" ]; then
      git push -u origin $BRANCH_NAME
      echo ""
      echo "✅ Pushed to branch: $BRANCH_NAME"
      echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    else
      git push
    fi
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
    if [ -n "$BRANCH_NAME" ]; then
      git push -u origin $BRANCH_NAME
      echo ""
      echo "✅ Pushed to branch: $BRANCH_NAME"
      echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    else
      git push
    fi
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
    if [ -n "$BRANCH_NAME" ]; then
      git push -u origin $BRANCH_NAME
      echo ""
      echo "✅ Pushed to branch: $BRANCH_NAME"
      echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    else
      git push
    fi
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
    echo "Usage: ./scripts/trigger-scenario.sh <scenario> [branch-name]"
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
    echo "Branch-based PR testing (recommended):"
    echo "  ./scripts/trigger-scenario.sh both-fail test-scenario-1"
    echo "  # Creates branch 'test-scenario-1', pushes, shows PR link"
    echo "  # Open the PR link to create the pull request"
    echo "  # Bot will comment on the PR with failures"
    echo ""
    echo "  ./scripts/trigger-scenario.sh vercel-fix"
    echo "  # Fixes Vercel, bot updates comment"
    echo ""
    echo "Example test sequences:"
    echo "  1. Test Vercel resolution:"
    echo "     ./scripts/trigger-scenario.sh vercel-fail test-vercel-1"
    echo "     # Create PR, wait for comment"
    echo "     ./scripts/trigger-scenario.sh vercel-fix"
    echo ""
    echo "  2. Test merged → Vercel resolves:"
    echo "     ./scripts/trigger-scenario.sh both-fail test-merged-1"
    echo "     # Create PR, wait for merged comment"
    echo "     ./scripts/trigger-scenario.sh vercel-fix"
    echo ""
    echo "  3. Test merged → GitHub resolves:"
    echo "     ./scripts/trigger-scenario.sh both-fail test-merged-2"
    echo "     # Create PR, wait for merged comment"
    echo "     ./scripts/trigger-scenario.sh github-fix"
    echo ""
    echo "  4. Test both resolve:"
    echo "     ./scripts/trigger-scenario.sh both-fail test-both-1"
    echo "     # Create PR, wait for merged comment"
    echo "     ./scripts/trigger-scenario.sh both-fix"
    exit 1
    ;;
esac
