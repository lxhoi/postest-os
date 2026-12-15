# Postest

A macOS dashboard for composing posts and tracking weekly activity on your Facebook, Instagram, Threads, TikTok, LinkedIn, Behance, and Portfolio website profiles.

The app icon is rasterized from `app icon.svg` during the build.

## Draft a post with Antigravity, Claude, or Codex

Click a platform row or card to compose for that channel. Hover over the ↗ button to see the profile destination and click it to open the profile. The + and − buttons adjust weekly counts independently.

The Behance composer includes a cover, title, up to 10 comma-separated tags, up to three categories, tools, visibility, content rating, description, license and comment settings. Choose **Save as Draft** to request a Behance draft or **Publish** to review before publishing. LinkedIn supports text posts, image carousels, and video for [lexuanhoibrands](https://www.linkedin.com/in/lexuanhoibrands/).

### Quick Post and Smart Upload

Drop files or a folder on a dashboard row or card to start a post for that channel. Drop on empty dashboard space or the Dock icon to open the general composer. If a draft exists, add files to it or move it to the queue and start fresh. Use **Soạn bài** (`⌘N`) for manual entry and `⌘⇧V` to paste media. The composer saves work locally by entry point and by edited post, including when dismissed from outside.

- Each import sorts paths in natural order and skips hidden files and duplicate content. Filenames can contain arbitrary numbers. New batches append to the gallery.
- Click thumbnails to select multiple files, drag to reorder, double-click to preview or select and press Space. Use the toolbar to move or delete a selection, and undo the last deletion before importing more files. The star selects the Behance cover.
- Review the image and video destinations above the form. TikTok, Reels and LinkedIn Video receive video. Other formats receive images. LinkedIn also supports a text-only post.

### AI Auto-fill

Expand **AI Auto-fill** and select **Tạo gợi ý**. This sends up to eight resized image or video samples, the shared caption, title, brief and optional reference URL to the local signed-in CLI of the session app picked on the home screen (Codex via `codex exec`, Claude via `claude -p`; Antigravity has no headless command yet, so pick Claude or Codex for auto-fill). Paste media with `⇧⌘V`. The URL is context only. Select the language and tone, review the copy, then regenerate or apply it. Individual channel text overrides the common caption. Leave an override empty to use the common text. The posting prompt excludes private AI notes and the reference field.

### Posting Queue

Save with `⌘S` and open **Hàng đợi** with `⌘J`. Filter by **Nháp**, **Đang chuẩn bị**, **Chờ duyệt**, **Lỗi** or **Đã đăng**. A mixed post can appear under several filters. Use each channel's menu to change its status or open only that channel. The main action retries failed channels first, otherwise it opens draft channels. In **Sửa bài**, select **Mở lại Codex** to resume preparation when the selection includes **Đang chuẩn bị** channels and no failed or draft channels. Channels awaiting review or already published stay excluded until you mark them as drafts. Opening the agent starts preparation. Review and publication are tracked manually because external chats do not report completion. Weekly counts remain independent.

- **Home session app switcher & 1-click AI agent**: Choose **Antigravity**, **Claude**, or **Codex** directly on the home screen for your current working session—all audit, composer, and queue actions follow your selection, and split launch buttons let you switch anytime.
- **Menu bar & quick dashboard controls**: Access Postest quickly from the macOS menu bar icon, use `+` / `−` steppers on each channel card/row to adjust weekly counts directly, and open the Portfolio website, GitHub repo, or local codebase folder from the dashboard header.

The selected agent receives a prefilled request, prepares social posts in Chrome (stopping for your confirmation before publishing), and for Portfolio adds the new project in the selected website codebase and automatically commits and pushes all changes to `https://github.com/lxhoi/hoiest`. Chrome/Browser access and signed-in social accounts must already be available to the selected agent.

## Defaults

- Facebook: 3 posts/week
- Instagram: 3 posts/week
- Threads: 7 posts/week

The overview shows each platform tile with its weekly count against the goal set with **Mục tiêu**; select the arrow on a tile to open its profile. Pick your session app (**Antigravity**, **Claude**, or **Codex**) on the home screen, then select **Rà soát** and confirm to open a read-only audit prompt for the current week. The audit starts only after you press **Gửi** in the selected agent. Postest reloads verified counts from `progress.json` automatically. The request excludes stories, comments, likes, and shares, and asks the agent not to guess dates it cannot verify. Facebook opens the profile for the signed-in account; Instagram, Threads, and TikTok open `hoiest.design`; Behance opens `hoiest`; Portfolio opens `https://hoiest.vercel.app` (backed by `https://github.com/lxhoi/hoiest`). Draft media remains in the local `Posting Drafts` folder.

## Install

Run `./install-login-reminder.sh` once. The app will be launched at each macOS login and opens its reminder window. The `Postest.app` bundle stays in this project folder, so keep the folder in place.

## Sync with Codex on another Mac

Clone this GitHub repository on the other Mac and build/run Postest from inside the cloned project folder. The app reads and writes `progress.json` beside the project, and Git tracks that file. Each time Postest opens, it waits for `git pull --ff-only` to finish, then loads the latest progress. After changing goals or counts, ask Codex in that project to commit and push `progress.json`; the other Mac will receive it the next time Postest opens. Sync from one Mac at a time to avoid Git conflicts. The app bundle should remain inside its project folder so both copies use the repository’s `progress.json`. Git authentication must already work on each Mac. If pull fails, Postest keeps using its local progress.

To remove the login launch, run:

```sh
launchctl bootout "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.local.postest.plist"
rm "$HOME/Library/LaunchAgents/com.local.postest.plist"
```

Post counts are checked only when you request a Codex audit; the app does not poll social platforms in the background.

## Tests

Run `bash tests/run.sh` on macOS. The suite uses temporary files, a stub Codex executable and an intercepted URL opener.
