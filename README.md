# Term 4 Study Buddy

Study planner + Pomodoro + revision tracker built with Flutter.

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Deploy to GitHub Pages

This repo includes a workflow at `.github/workflows/deploy_github_pages.yml`.
It auto-builds and deploys on every push to `main`.

1. Push this project to a GitHub repository.
2. In GitHub, open `Settings` -> `Pages`.
3. Under **Build and deployment**, set **Source** to `GitHub Actions`.
4. Push to `main` (or run the workflow manually from the **Actions** tab).
5. Your site will be published at:
   - `https://<username>.github.io/<repo>/` for normal repos
   - `https://<username>.github.io/` for `<username>.github.io` repos

The workflow automatically sets the correct Flutter `--base-href` for both cases.
