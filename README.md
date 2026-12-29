# CI/CD Deployment Demo

An interactive single-page demo that explains the CI/CD deployment process step by step,
plus a real pipeline in this repo that follows the same stages.

## Live environments

- **Production:** https://ankilmodi.github.io/cicd/
- **Staging:** https://ankilmodi.github.io/cicd/staging/

## The real pipeline (`.github/workflows/deploy.yml`)

Every push to `main` runs these jobs in order. Any failure stops the chain before production:

| Job | Stage | What it does |
|---|---|---|
| `build` | Build | Checks out the commit, assembles `dist/`, stamps the build with the commit SHA |
| `test` | Test | Validates the built files; a red job blocks all later stages |
| `artifact` | Artifact | Publishes the immutable `release-<sha>` artifact reused by both deploys |
| `deploy-staging` | Deploy staging | Validates the staging copy of the release artifact (served at `/cicd/staging/` alongside production) |
| `deploy-production` | Approval → prod | Waits for reviewer approval of the `production` environment, then deploys the artifact to the site root |
| `monitor` | Monitor | Verifies both live endpoints return HTTP 200 with this build's stamp |
| `deploy-vercel` | Vercel (optional) | Deploys the same site to Vercel when `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` repository secrets are set |

The approval gate is a GitHub **environment protection rule** (`production` requires a reviewer),
which is what distinguishes Continuous Delivery from Continuous Deployment here.

## Deploying a change

```bash
git add .
git commit -m "update demo"
git push origin main
```

Then open the Actions tab: the run pauses at "6-7 · Approval gate → Deploy production"
until someone approves it (also reviewable under Settings → Environments → production).

## Local usage

- Open `index.html` directly in a browser, or
- Serve from XAMPP: http://localhost/CICD/index.html
