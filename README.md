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
| `deploy-production` | Deploy prod | Deploys the artifact to the site root automatically — every push to `main` goes live (Continuous Deployment) |
| `monitor` | Monitor | Verifies both live endpoints return HTTP 200 with this build's stamp |

This is full Continuous Deployment: a push to `main` reaches the live production UI automatically,
with no manual approval step. A failing check anywhere stops the chain before production.

## Deploying a change

```bash
git add .
git commit -m "update demo"
git push origin main
```

Then open the Actions tab: every push runs the full chain and deploys to production automatically — no approval step.

## Local usage

- Open `index.html` directly in a browser, or
- Serve from XAMPP: http://localhost/CICD/index.html
