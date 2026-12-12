# Workspace Rules

## Auto-Commit and Push to GitHub
- Remote repository: `https://github.com/lxhoi/postest-os` (`origin`, branch `main`).
- Whenever any code, assets, documentation, configuration, or `progress.json` is modified in this workspace, automatically stage all non-ignored changes (`git add -A`), commit with a clear, concise message describing the change, and push to `origin main` before finishing the task.
- Respect `.gitignore` so local build artifacts (`*.app/`), `Posting Drafts/`, and `.DS_Store` are never committed.
- Whenever `SocialPostingReminder.swift` or bundled resources change, rebuild `Postest.app` so the local app bundle stays in sync with the pushed code.
