# Postest

A small macOS popup that tracks weekly posting goals for Facebook, Instagram, and Threads.

The app icon is rasterized from `app icon.svg` during the build.

## Draft a post with Codex

Click **Soạn bài**, add or drag in multiple images and videos, enter a caption, and select Facebook, Instagram, Threads, and/or TikTok. All chosen media are copied into `Posting Drafts` in this project so Codex can access them. Videos are designated for TikTok. **Mở chat Codex** opens a new Codex chat in this project with the request prefilled; press Send in Codex to start. Codex is asked to prepare each selected post in Chrome, then stop and wait for your confirmation before publishing. Chrome/Browser access and signed-in social accounts must already be available to Codex.

## Defaults

- Facebook: 3 posts/week
- Instagram: 3 posts/week
- Threads: 7 posts/week

Use **Đã đăng** to count a post and **Hoàn tác** to correct a tap. Use the slider button to change weekly goals. Progress resets automatically when the ISO week changes (Monday, local time). To sync, choose a folder in iCloud Drive from the popup; macOS grants access through its folder picker. The app stores that folder permission locally on each Mac.

## Install

Run `./install-login-reminder.sh` once. The app will be launched at each macOS login and opens its reminder window. The `Postest.app` bundle stays in this project folder, so keep the folder in place.

## Use on another Mac

Make sure both Macs use the same Apple Account and have iCloud Drive enabled. On each Mac, install the app and run `./install-login-reminder.sh` once. In the popup, choose the same folder in iCloud Drive on both devices. Allow iCloud a moment to sync after changing progress on one Mac before editing it on the other.

To remove the login launch, run:

```sh
launchctl bootout "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.local.postest.plist"
rm "$HOME/Library/LaunchAgents/com.local.postest.plist"
```

Weekly progress is updated manually with **Đã đăng**; the app does not read the social platforms to count posts automatically.
