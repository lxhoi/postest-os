# Postest

A small macOS popup that tracks weekly posting goals for Facebook, Instagram, and Threads.

The app icon is rasterized from `app icon.svg` during the build.

## Draft a post with Codex

Click **Soạn bài**, add or drag in multiple images and videos, enter a caption, and select Facebook, Instagram, Threads, and/or TikTok. All chosen media are copied into `Posting Drafts` in this project so Codex can access them. Videos are designated for TikTok. **Mở chat Codex** opens a new Codex chat in this project with the request prefilled; press Send in Codex to start. Codex is asked to prepare each selected post in Chrome, then stop and wait for your confirmation before publishing. Chrome/Browser access and signed-in social accounts must already be available to Codex.

## Defaults

- Facebook: 3 posts/week
- Instagram: 3 posts/week
- Threads: 7 posts/week

Use **Đã đăng** to count a post and **Hoàn tác** to correct a tap. Use the slider button to change weekly goals. Progress resets automatically when the ISO week changes (Monday, local time). Weekly goals and counts are stored in the project’s `progress.json`, so Codex can sync them with this GitHub repository. The **Cập nhật** button pulls and reloads the latest progress. The profile icons open the Facebook profile for the signed-in account and the `hoiest.design` Instagram, Threads, and TikTok profiles. Draft media remains in the local `Posting Drafts` folder.

## Install

Run `./install-login-reminder.sh` once. The app will be launched at each macOS login and opens its reminder window. The `Postest.app` bundle stays in this project folder, so keep the folder in place.

## Sync with Codex on another Mac

Clone this GitHub repository on the other Mac and build/run Postest from inside the cloned project folder. The app reads and writes `progress.json` beside the project, and Git tracks that file. Each time Postest opens, it waits for `git pull --ff-only` to finish, then loads the latest progress. After changing goals or counts, ask Codex in that project to commit and push `progress.json`; the other Mac will receive it the next time Postest opens. Sync from one Mac at a time to avoid Git conflicts. The app bundle should remain inside its project folder so both copies use the repository’s `progress.json`. Git authentication must already work on each Mac. If pull fails, Postest keeps using its local progress.

To remove the login launch, run:

```sh
launchctl bootout "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.local.postest.plist"
rm "$HOME/Library/LaunchAgents/com.local.postest.plist"
```

Weekly progress is updated manually with **Đã đăng**; the app does not read the social platforms to count posts automatically.
