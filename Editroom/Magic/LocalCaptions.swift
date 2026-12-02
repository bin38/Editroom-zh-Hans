import Foundation

/// Local's captions ("add captions", "subtitles please", "remove the captions"): the caption track, with what's
/// said in the picked clips, or with everyone talking in the edit. Words in quotes are a title, not captions.
@MainActor
enum LocalCaptions {
    static func asks(_ request: String, project p: Project) -> Bool {
        let t = request.lowercased()
        guard ["caption", "subtitle", "closed caption", "transcribe the", "words on screen as they talk"].contains(where: { t.contains($0) })
        else { return false }
        // "a caption saying 'Day one'" is a title; a new cut is left to Local's cut (captions can be asked for after).
        if LocalBrain.quotedWords(request) != nil { return false }
        if LocalTitle.newCut(request) { return false }
        return removes(request) || p.clips.contains { $0.kind == .audio }
    }

    /// A new cut asked for with captions ("make a 12s edit with captions"): captioned once it's made.
    static func wantedWithCut(_ request: String) -> Bool {
        let t = request.lowercased()
        return ["caption", "subtitle"].contains(where: { t.contains($0) }) && !removes(request)
            && LocalBrain.quotedWords(request) == nil
    }

    /// Captions everyone talking in the edit as it is now (heard first), in the same undo step as the cut. Says what it did.
    static func addToCut(model: EditorModel) async -> String {
        let p = model.project
        let targets = p.unlocked(p.defaultCaptionTargets)
        guard !targets.isEmpty else { return "片段中没有语音，无法生成字幕。" }
        for c in p.clips where targets.contains(c.id) {
            if let id = c.assetID, let url = model.media.soundURL(id) { _ = await Transcripts.shared.ready(url, limit: 60) }
        }
        model.amendLastStep { $0.addCaptions(targets) }
        let count = model.captionBlocks.count
        return count == 0 ? "已添加字幕轨道，但未识别到语音。"
            : "已生成 \(count) 条字幕。"
    }

    static func removes(_ request: String) -> Bool {
        let t = request.lowercased()
        return ["remove", "delete", "take off", "take away", "get rid", "no caption", "no subtitle", "without caption",
                "without subtitle", "turn off", "hide the caption", "hide caption"].contains { t.contains($0) }
    }

    /// The clips whose speech to caption: the picked ones (their sound), or everyone talking.
    static func targets(pointers: MagicPointers, project p: Project) -> Set<UUID> {
        let picked = p.captionTargets(Set(pointers.selected))
        return p.unlocked(picked.isEmpty ? p.defaultCaptionTargets : picked)
    }

    static func plan(request: String, pointers: MagicPointers, project p: Project,
                     transcript: (MediaAsset) -> Transcript?) -> LocalPointed.Outcome {
        if removes(request) {
            guard p.captions != nil else { return LocalPointed.Outcome(said: "没有可移除的字幕。") }
            let edits: [MagicEdit] = [.change(nil, "移除字幕") { $0.removeCaptionTrack() }]
            return LocalPointed.Outcome(plan: MCPDraft.plan(base: p, edits: edits), said: "已移除字幕。")
        }
        let targets = targets(pointers: pointers, project: p)
        guard !targets.isEmpty else {
            return LocalPointed.Outcome(said: "未找到可生成字幕的语音。请选择有声片段后重试。")
        }
        var after = p
        after.addCaptions(targets)
        let count = CaptionLayout.blocks(after, transcript: transcript).count
        let edits: [MagicEdit] = [.change(targets.first, "字幕") { $0.addCaptions(targets) }]
        let said = count == 0
            ? "已添加字幕轨道，但所选片段中未识别到语音。"
            : "已在字幕轨道上生成 \(count) 条字幕。"
        return LocalPointed.Outcome(plan: MCPDraft.plan(base: p, edits: edits), said: said)
    }
}
