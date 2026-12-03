//  WHAT: The runtime over Inkling 2 Mini. Without a model: both roles name the one model, its answer's frame is held
//        for the first two tokens only, the tower is asked the whole ask and reads a picture in 40-pixel tiles, and a
//        model that cannot see refuses a look before anything loads. With CRAFTED_MLX_LIVE=1 and the model in the shared
//        home: an answer with no thought and no frame markers, and a fixture's poster read by Inkling's own tower.

import CraftedCore
import CraftedForge
@testable import CraftedMLX
@testable import CraftedRuntime
import Foundation
import Testing

@Suite struct InklingRuntimeTests {
    @Test func bothRolesAreTheOneModel() {
        #expect(ForgeModelRole.coder.kind == .inkling && ForgeModelRole.vision.kind == .inkling)
        #expect(ModelCatalog.spec(ForgeModelRole.vision.kind) == MLXModelRuntime.shared.spec)
    }

    @Test func theAnswersFrameIsHeldForItsTwoTokensOnly() {
        let opening = [200_001, 200_004]  // <|message_model|>, <|content_text|>
        #expect(OpeningProcessor.held(opening, after: 0) == 200_001)
        #expect(OpeningProcessor.held(opening, after: 1) == 200_004)
        #expect(OpeningProcessor.held(opening, after: 2) == nil, "then the model chooses")
        #expect(OpeningProcessor.held(opening, after: -1) == nil)
        #expect(InklingAnswer.context["reasoning_effort"] as? String == "none")
    }

    @Test func theTowerIsAskedTheWholeAsk() {
        #expect(MLXModelRuntime.ownVisionQuestion(system: " The skill. \n", user: "Piece: poster.png")
                == "The skill.\n\nPiece: poster.png")
        #expect(MLXModelRuntime.ownVisionQuestion(system: "", user: "Piece: poster.png") == "Piece: poster.png")
        // A 1200×1600 poster bounded to 1540 px on its long side, in 40-pixel tiles, none resized.
        #expect(MLXModelRuntime.ownVisionTiles(width: 1155, height: 1540) == 29 * 39)
        #expect(MLXModelRuntime.ownVisionTiles(width: 40, height: 40) == 1 && MLXModelRuntime.ownVisionTiles(width: 41, height: 1) == 2)
    }

    @Test func aModelThatCannotSeeRefusesALookBeforeLoading() async {
        var blind = ModelCatalog.inkling2Mini
        blind.eyes = .none
        let runtime = MLXModelRuntime(spec: blind, home: ModelHome(huggingFace: FileManager.default.temporaryDirectory),
                                      plan: MemoryPlan(physicalBytes: 64 << 30, gpuWorkingSetBytes: nil))
        await #expect(throws: MLXRuntimeError.notVision("Inkling 2 Mini")) {
            _ = try await runtime.look(RuntimeAsk(system: "", user: "?", maxTokens: 8, temperature: 0), picture: .png(Data()))
        }
        let resident = await runtime.isResident()
        let vision = await LiveForgeModel(runtime: runtime).isResident(.vision)
        #expect(!resident && !vision)
    }
}

/// The real model, once for the suite. Run with `CRAFTED_MLX_LIVE=1 ./Scripts/dev/test.sh --filter InklingLive`.
@Suite("Inkling 2 Mini, live", .enabled(if: ProcessInfo.processInfo.environment["CRAFTED_MLX_LIVE"] == "1"), .serialized)
struct InklingLiveTests {
    static let runtime = MLXModelRuntime()
    static let poster = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("Fixtures/design/swiss-mono/poster-form-follows-grid.png")

    static func line(_ label: String, _ reply: RuntimeReply) {
        let rate = reply.seconds > 0 ? Double(reply.completionTokens) / reply.seconds : 0
        print(String(format: "[live] %@: %d in, %d out, %.1f s, %.1f tok/s, %@ · %@", label, reply.promptTokens,
                     reply.completionTokens, reply.seconds, rate, reply.finish.rawValue, reply.text.prefix(160).description))
    }

    @Test func loadsOnceForBothRoles() async throws {
        let started = Date()
        let model = LiveForgeModel(runtime: Self.runtime)
        try await model.prepare(.vision)
        print(String(format: "[live] loaded in %.1f s", Date().timeIntervalSince(started)))
        let vision = await model.isResident(.vision)
        let coder = await model.isResident(.coder)
        #expect(vision && coder, "one model serves both roles")
    }

    @Test func anAnswerComesWithoutAThought() async throws {
        let reply = try await Self.runtime.text(RuntimeAsk(
            system: "You answer with one JSON object and nothing else.",
            user: #"Return {"capital": "<the capital of France>"}."#, maxTokens: 64, temperature: 0))
        Self.line("text", reply)
        #expect(!reply.text.contains("<|"), "no frame markers in the reply")
        #expect(reply.text.contains("Paris"))
        #expect(reply.finish == .stop)
        #expect(reply.completionTokens < 40, "no thought spent the budget")
    }

    @Test func aWarmAnswerAtLength() async throws {
        let reply = try await Self.runtime.text(RuntimeAsk(
            system: "You write Swift.", user: "Write a Swift function that returns the n-th Fibonacci number, iteratively. Code only.",
            maxTokens: 400, temperature: 0))
        Self.line("swift", reply)
        #expect(reply.text.contains("func"))
        #expect(!reply.text.contains("<|"))
    }

    @Test func aPieceIsReadByItsOwnTower() async throws {
        let reply = try await Self.runtime.look(RuntimeAsk(
            system: "You look at design pieces and say what is on them, exactly.",
            user: "Which words are set largest on this poster? Answer with those words only.", maxTokens: 32, temperature: 0),
            picture: .file(Self.poster))
        Self.line("look", reply)
        #expect(reply.text.lowercased().contains("form follows grid"))
        #expect(reply.promptTokens > 29 * 39, "the picture's tiles are counted")
        let second = try await Self.runtime.look(RuntimeAsk(
            system: "You look at design pieces and say what is on them, exactly.",
            user: "What colour is the bar at the top left? One word.", maxTokens: 8, temperature: 0), picture: .file(Self.poster))
        Self.line("look again", second)
        #expect(second.text.lowercased().contains("red"))
    }
}
