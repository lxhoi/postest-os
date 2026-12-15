
@main
struct PostingTests {
    @MainActor
    static func main() async throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let folder = root.appendingPathComponent("Gallery", isDirectory: true)
        let child = folder.appendingPathComponent("Extra", isDirectory: true)
        try fm.createDirectory(at: child, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: root) }
        for name in ["10.png", "2.png", "1.png", ".hidden.png", "skip.txt"] {
            try Data(name.utf8).write(to: folder.appendingPathComponent(name))
        }
        try Data("1.png".utf8).write(to: child.appendingPathComponent("duplicate.jpg"))
        let video = child.appendingPathComponent("film.mp4")
        try Data("video".utf8).write(to: video)
        let batch = SmartUpload.collect([folder], existing: [], project: root)
        precondition(batch.urls.map(SmartUpload.name) == ["1.png", "2.png", "10.png", "film.mp4"], "\(batch)")
        precondition(batch.duplicates == 1 && batch.failed == 0)
        precondition(SmartUpload.collect([folder], existing: batch.urls, project: root).duplicates == 5)
        print("PASS  Folder import, natural order, hash deduplication")

        let id = UUID()
        let legacy = """
        {"id":"\(id)","caption":"caption","networks":["LinkedIn","Behance"],"mediaPaths":[],"status":"Đã gửi AI","createdAt":"2025-01-01T00:00:00Z"}
        """
        try Data(legacy.utf8).write(to: root.appendingPathComponent("Posting Drafts/\(id).json"))
        var opened = [URL]()
        var shouldOpen = true
        let store = PreparedPostStore(projectURL: root) { url in opened.append(url); return shouldOpen }
        let old = store.posts[0]
        precondition(old.state("LinkedIn") == .sent && old.nextChannels.isEmpty)
        precondition(!store.open(old, using: .codex) && opened.isEmpty)
        store.setStatus(old, to: .posted, channels: ["LinkedIn"])
        store.setStatus(old, to: .failed, channels: ["Behance"])
        let writing = WritingOptions(brief: "PRIVATE_BRIEF", reference: "PRIVATE_LINK", captions: ["LinkedIn": "PRIVATE_OTHER", "Behance": "BEHANCE_TEXT"])
        precondition(store.save(editingPostID: id, caption: "SHARED", networks: [.linkedin, .behance, .tiktok],
                                mediaURLs: batch.urls, portfolioCodebasePath: nil, portfolioRepoURL: nil, writing: writing))
        precondition(store.posts[0].nextChannels == ["Behance"])
        precondition(store.open(old, using: .codex))
        let prompt = URLComponents(url: opened[0], resolvingAgainstBaseURL: false)!.queryItems!.first { $0.name == "prompt" }!.value!
        precondition(prompt.contains("BEHANCE_TEXT") && prompt.contains("1.png"))
        precondition(!prompt.contains("PRIVATE_") && !prompt.contains("film.mp4"))
        precondition(store.posts[0].state("LinkedIn") == .posted && store.posts[0].nextChannels == ["TikTok"])
        store.setStatus(old, to: .review, channels: ["Behance"])
        shouldOpen = false
        precondition(!store.open(old, using: .antigravity))
        let persisted = PreparedPostStore(projectURL: root).posts[0]
        precondition(persisted.contains(.review) && persisted.contains(.posted) && persisted.nextChannels == ["TikTok"])
        precondition(persisted.writing == writing)
        store.duplicate(persisted)
        precondition(store.posts[0].nextChannels.count == 3)
        store.delete(store.posts[0])
        precondition(fm.fileExists(atPath: batch.urls[0].path))
        print("PASS  Legacy migration, retries, caption isolation, media routing and persisted channel states")

        let images = try ["88.png", "86.png", "49.png"].map { name in
            let url = root.appendingPathComponent(name)
            try Data(name.utf8).write(to: url)
            return url
        }
        shouldOpen = true
        let selected: [Network] = [.instagram, .threads]
        precondition(store.save(caption: "Original", networks: [.facebook] + selected, mediaURLs: images,
                                portfolioCodebasePath: nil, portfolioRepoURL: nil))
        let social = store.posts[0]
        precondition(store.open(social, using: .codex))
        let sent = store.posts[0]
        precondition(sent.nextChannels.isEmpty && !store.open(sent, using: .codex))
        precondition(sent.launchChannels(["Instagram", "Threads"], allowReopen: true) == ["Instagram", "Threads"])
        precondition(sent.launchChannels(["Instagram", "LinkedIn"], allowReopen: true) == ["LinkedIn"])
        precondition(store.save(editingPostID: sent.id, caption: "Updated", networks: selected, mediaURLs: images,
                                portfolioCodebasePath: nil, portfolioRepoURL: nil))
        precondition(store.open(sent, using: .codex, allowReopen: true))
        let reopened = URLComponents(url: opened.last!, resolvingAgainstBaseURL: false)!.queryItems!.first { $0.name == "prompt" }!.value!
        precondition(reopened.contains("Updated") && reopened.contains("Instagram") && reopened.contains("Threads"))
        precondition(!reopened.contains("Facebook"))
        let positions = images.map { reopened.range(of: $0.path)!.lowerBound }
        precondition(positions == positions.sorted())
        store.setStatus(sent, to: .posted, channels: ["Instagram"])
        precondition(store.posts[0].launchChannels(["Instagram", "Threads"], allowReopen: true) == ["Threads"])
        store.setStatus(sent, to: .review, channels: ["Threads"])
        precondition(!store.open(sent, using: .codex, allowReopen: true))
        print("PASS  Explicit composer reopen, selected channels, arbitrary filenames in gallery order and protected statuses")

        let sample = root.appendingPathComponent("sample.png")
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 8, pixelsHigh: 8, bitsPerSample: 8,
                                     samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        try bitmap.representation(using: .png, properties: [:])!.write(to: sample)
        let draft = ComposerDraftSnapshot(caption: "Sample", networkRawValues: ["Behance"], mediaPaths: [sample.path],
                                          portfolioProjectTitle: "", portfolioCategoryRaw: "", writing: writing)
        let scope = UUID().uuidString
        ComposerDefaults.saveDraftSnapshot(draft, scope: scope)
        precondition(ComposerDefaults.loadDraftSnapshot(scope) == draft)
        precondition(ComposerDefaults.loadDraftSnapshot(scope + ".other") == nil)
        ComposerDefaults.clearDraftSnapshot(scope)
        precondition(ComposerDefaults.loadDraftSnapshot(scope) == nil)
        let stub = root.appendingPathComponent("mock-codex")
        let script = #"""
        #!/bin/sh
        set -eu
        while [ "$#" -gt 0 ]; do
          case "$1" in
            -o) shift; output="$1" ;;
            -i) shift; test -s "$1"; image="$1" ;;
            --output-schema) shift; grep -q Behance "$1" ;;
          esac
          shift
        done
        test -n "$image"
        grep -q PRIVATE_BRIEF
        echo '{"title":"Test","description":"Draft","cover":1,"captions":{"Behance":"Sample"},"tags":["a","b","c","d","e"],"categories":["Branding"]}' > "$output"
        """#
        try Data(script.utf8).write(to: stub)
        try fm.setAttributes([.posixPermissions: 0o700], ofItemAtPath: stub.path)
        let result = try await AutoFillResult.generate(draft: draft, executable: stub.path)
        precondition(result.captions["Behance"] == "Sample" && result.cover == 1)
        print("PASS  Scoped autosave, mock Codex process, image sampling, schema and response")

        precondition(AuditProvider.allCases == [.antigravity, .claude, .codex])
        let antigravityURL = URLComponents(url: AuditProvider.antigravity.launchURL(prompt: "hello", workspacePath: root.path)!, resolvingAgainstBaseURL: false)!
        precondition(antigravityURL.scheme == "antigravity" && antigravityURL.host == "open")
        precondition(antigravityURL.queryItems?.first(where: { $0.name == "prompt" })?.value == "hello")
        let claudeURL = URLComponents(url: AuditProvider.claude.launchURL(prompt: "hello", workspacePath: root.path)!, resolvingAgainstBaseURL: false)!
        precondition(claudeURL.scheme == "claude" && claudeURL.host == "code" && claudeURL.path == "/new")
        precondition(claudeURL.queryItems?.first(where: { $0.name == "folder" })?.value == root.path)
        precondition(claudeURL.queryItems?.first(where: { $0.name == "prompt" })?.value == "hello")
        let codexURL = URLComponents(url: AuditProvider.codex.launchURL(prompt: "hello", workspacePath: root.path)!, resolvingAgainstBaseURL: false)!
        precondition(codexURL.scheme == "codex" && codexURL.host == "new")
        precondition(codexURL.queryItems?.first(where: { $0.name == "path" })?.value == root.path)
        precondition(store.save(caption: "Claude post", networks: [.instagram], mediaURLs: images,
                                portfolioCodebasePath: nil, portfolioRepoURL: nil))
        let claudePost = store.posts[0]
        precondition(store.open(claudePost, using: .claude))
        let openedClaude = URLComponents(url: opened.last!, resolvingAgainstBaseURL: false)!
        let claudePrompt = openedClaude.queryItems!.first { $0.name == "prompt" }!.value!
        precondition(openedClaude.scheme == "claude" && openedClaude.host == "code" && openedClaude.path == "/new")
        precondition(openedClaude.queryItems?.first(where: { $0.name == "folder" })?.value == root.path)
        precondition(claudePrompt.contains("Claude post") && claudePrompt.contains("Dùng Chrome/Browser đã kết nối với Claude"))
        print("PASS  Agent URL generation for Antigravity, Claude, and Codex")
    }
}
