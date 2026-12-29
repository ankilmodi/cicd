# CI/CD Deployment Demo

An interactive single-page demo that explains the CI/CD deployment process step by step
(commit → build → test → artifact → staging → approval → production → monitor).

## Live site (GitHub Pages)

https://ankilmodi.github.io/cicd/

## Local usage

- Open `index.html` directly in a browser, or
- Serve from XAMPP: http://localhost/CICD/index.html

## How the real pipeline works

| Stage | What happens here |
|---|---|
| Trigger | `git push` to `main` starts the workflow (`.github/workflows/deploy.yml`) |
| Build/CI | Workflow validates the site files and uploads a Pages artifact |
| Deploy/CD | `actions/deploy-pages` publishes the artifact to GitHub Pages |
| Monitor | Check the Actions tab for run status; the site URL always serves the latest green build |

Failing checks block deployment — nothing is published from a broken commit.

## Deploying a change

```bash
git add .
git commit -m "update demo"
git push origin main
```

The workflow runs automatically and the live site updates in about a minute.
