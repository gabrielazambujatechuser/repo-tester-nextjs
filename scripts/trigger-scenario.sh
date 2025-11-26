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
    
  "reset-vercel-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger Vercel failure only"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger Vercel failure only
    echo "🔧 Triggering Vercel failure"
    rm -f FAIL_GITHUB
    touch FAIL_VERCEL
    git add FAIL_VERCEL
    git commit -m "test: trigger Vercel failure"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with Vercel failure"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-github-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger GitHub workflow failure (backward compatible)"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger GitHub workflow failure (backward compatible with old FAIL_GITHUB)
    echo "🔧 Triggering GitHub workflow failure"
    rm -f FAIL_VERCEL FAIL_GITHUB_LINT FAIL_GITHUB_TEST
    touch FAIL_GITHUB_WORKFLOW
    git add FAIL_GITHUB_WORKFLOW
    git commit -m "test: trigger GitHub workflow failure"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with GitHub workflow failure"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-both-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger both failures"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger both failures
    echo "🔧 Triggering both GitHub and Vercel failures"
    touch FAIL_GITHUB FAIL_VERCEL
    git add FAIL_GITHUB FAIL_VERCEL
    git commit -m "test: trigger both GitHub and Vercel failures"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with both failures"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-github-lint-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger GitHub lint failure"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger GitHub lint failure only
    echo "🔧 Triggering GitHub lint failure"
    rm -f FAIL_GITHUB_TEST FAIL_GITHUB_WORKFLOW
    touch FAIL_GITHUB_LINT
    git add FAIL_GITHUB_LINT
    git commit -m "test: trigger GitHub lint failure"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with GitHub lint failure"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-github-test-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger GitHub test failure"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger GitHub test failure only
    echo "🔧 Triggering GitHub test failure"
    rm -f FAIL_GITHUB_LINT FAIL_GITHUB_WORKFLOW
    touch FAIL_GITHUB_TEST
    git add FAIL_GITHUB_TEST
    git commit -m "test: trigger GitHub test failure"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with GitHub test failure"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-github-workflow-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger GitHub workflow failure"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger GitHub workflow failure only
    echo "🔧 Triggering GitHub workflow failure"
    rm -f FAIL_GITHUB_LINT FAIL_GITHUB_TEST
    touch FAIL_GITHUB_WORKFLOW
    git add FAIL_GITHUB_WORKFLOW
    git commit -m "test: trigger GitHub workflow failure"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with GitHub workflow failure"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
    ;;
    
  "reset-github-all-fail")
    echo "🔄 Scenario: Delete branch, create new one, trigger all GitHub failures (lint, test, workflow)"
    CURRENT_BRANCH=$(git branch --show-current)
    
    if [ -z "$BRANCH_NAME" ]; then
      BRANCH_NAME=$CURRENT_BRANCH
    fi
    
    # Switch to main or master before deleting
    BASE_BRANCH="main"
    if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      BASE_BRANCH="master"
    fi
    
    if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
      echo "📌 Switching to base branch: $BASE_BRANCH"
      git checkout "$BASE_BRANCH"
    fi
    
    # Delete local branch if it exists
    if git rev-parse --verify "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting local branch: $BRANCH_NAME"
      git branch -D "$BRANCH_NAME"
    fi
    
    # Delete remote branch if it exists
    if git ls-remote --exit-code --heads origin "$BRANCH_NAME" >/dev/null 2>&1; then
      echo "🗑️  Deleting remote branch: $BRANCH_NAME"
      git push origin --delete "$BRANCH_NAME" 2>/dev/null || true
    fi
    
    # Create new branch
    echo "🌿 Creating new branch: $BRANCH_NAME"
    git checkout -b "$BRANCH_NAME"
    
    # Trigger all GitHub failures
    echo "🔧 Triggering all GitHub failures (lint, test, workflow)"
    touch FAIL_GITHUB_LINT FAIL_GITHUB_TEST FAIL_GITHUB_WORKFLOW
    git add FAIL_GITHUB_LINT FAIL_GITHUB_TEST FAIL_GITHUB_WORKFLOW
    git commit -m "test: trigger all GitHub failures (lint, test, workflow)"
    
    # Push the new branch
    echo "📤 Pushing to origin"
    git push -u origin "$BRANCH_NAME"
    
    echo ""
    echo "✅ Branch '$BRANCH_NAME' recreated and pushed with all GitHub failures"
    echo "🔗 Create PR: https://github.com/gabrielazambujatechuser/repo-tester-nextjs/compare/$BRANCH_NAME?expand=1"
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
