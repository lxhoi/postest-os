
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
        precondition(SmartUpload.gaps(batch.urls) == "Thiếu số 3–9")
        precondition(SmartUpload.collect([folder], existing: batch.urls, project: root).duplicates == 5)
        print("PASS  Folder import, natural order, gaps, hash deduplication")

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
    }
}
