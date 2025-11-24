# Webhook Testing Repository

This Next.js repository is designed to test GitHub Actions and Vercel deployment webhook scenarios, including various failure and resolution combinations.

## 🎯 Purpose

Test the following scenarios for webhook-based comment systems:

1. **Vercel Resolution**: Trigger Vercel failure → Fix Vercel → Verify resolution
2. **Merged → Vercel Resolves**: Both fail → Fix Vercel → Verify GitHub-only comment
3. **Merged → GitHub Resolves**: Both fail → Fix GitHub → Verify Vercel-only comment  
4. **Both Resolve**: Both fail → Fix both → Verify full resolution

## 🚀 Setup

### 1. Install Dependencies

```bash
npm install
```

### 2. Connect to GitHub

This repository includes a GitHub Actions workflow (`.github/workflows/test-workflow.yml`) that will run automatically on pushes to `main` or `test-*` branches.

### 3. Connect to Vercel

1. Go to [Vercel](https://vercel.com) and import this repository
2. Deploy the project
3. Vercel will use the custom build command in `vercel.json`

### 4. Make Trigger Script Executable

```bash
chmod +x scripts/trigger-scenario.sh
```

## 🧪 How It Works

### Super Simple Failure Triggers

- **GitHub Actions fails** when `FAIL_GITHUB` file exists in the repo
- **Vercel deployment fails** when `FAIL_VERCEL` file exists in the repo

That's it! No complex configuration needed.

### Triggering Scenarios

Use the provided script to trigger different scenarios:

```bash
# Trigger Vercel failure
./scripts/trigger-scenario.sh vercel-fail

# Fix Vercel
./scripts/trigger-scenario.sh vercel-fix

# Trigger GitHub Actions failure
./scripts/trigger-scenario.sh github-fail

# Fix GitHub Actions
./scripts/trigger-scenario.sh github-fix

# Trigger BOTH failures
./scripts/trigger-scenario.sh both-fail

# Fix BOTH
./scripts/trigger-scenario.sh both-fix

# Clean up (remove trigger files without committing)
./scripts/trigger-scenario.sh clean
```

## 📋 Test Scenarios

### Scenario 1: Test Vercel Resolution

```bash
./scripts/trigger-scenario.sh vercel-fail
# Wait for Vercel deployment to fail and comment to be posted
./scripts/trigger-scenario.sh vercel-fix
# Verify comment is marked as resolved
```

### Scenario 2: Test Merged → Vercel Resolves

```bash
./scripts/trigger-scenario.sh both-fail
# Wait for both to fail and merged comment to be created
./scripts/trigger-scenario.sh vercel-fix
# Verify comment converts to GitHub-only
```

### Scenario 3: Test Merged → GitHub Resolves

```bash
./scripts/trigger-scenario.sh both-fail
# Wait for both to fail and merged comment to be created
./scripts/trigger-scenario.sh github-fix
# Verify comment converts to Vercel-only
```

### Scenario 4: Test Both Resolve

```bash
./scripts/trigger-scenario.sh both-fail
# Wait for both to fail
./scripts/trigger-scenario.sh vercel-fix
# Wait for Vercel to resolve
./scripts/trigger-scenario.sh github-fix
# Verify comment is fully resolved

# OR fix both at once:
./scripts/trigger-scenario.sh both-fail
./scripts/trigger-scenario.sh both-fix
```

## 🔍 Verification

### Check GitHub Actions

Visit `https://github.com/YOUR_USERNAME/YOUR_REPO/actions` to see workflow runs.

### Check Vercel Deployments

Visit your Vercel dashboard to see deployment status.

### Health Check Endpoint

Once deployed, visit `https://your-deployment.vercel.app/api/health` to verify the deployment is running.

## 📁 Key Files

- `.github/workflows/test-workflow.yml` - GitHub Actions workflow that checks for `FAIL_GITHUB`
- `scripts/vercel-build.js` - Vercel build script that checks for `FAIL_VERCEL`
- `scripts/trigger-scenario.sh` - Helper script to trigger scenarios
- `vercel.json` - Vercel configuration with custom build command
- `FAIL_GITHUB` - When this file exists, GitHub Actions fails
- `FAIL_VERCEL` - When this file exists, Vercel deployment fails

## 🛠️ Manual Testing

You can also manually create/remove the trigger files:

```bash
# Trigger GitHub failure
touch FAIL_GITHUB
git add FAIL_GITHUB
git commit -m "test: trigger GitHub failure"
git push

# Fix GitHub
rm FAIL_GITHUB
git add FAIL_GITHUB
git commit -m "fix: resolve GitHub failure"
git push
```

## 💡 Tips

- Each scenario script automatically commits and pushes changes
- You can trigger workflows manually from GitHub Actions UI
- Check webhook delivery in GitHub Settings → Webhooks
- Monitor Vercel deployments in real-time from the dashboard
- Use `git log --oneline` to see your test scenario commits
