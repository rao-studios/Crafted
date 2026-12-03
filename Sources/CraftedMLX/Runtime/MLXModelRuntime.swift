//  WHAT: The model runtime: loads Crafted's model, Inkling 2 Mini, from the shared home, asks it in text or with one
//        picture, and lets it go so its memory really returns to the Mac.
//  IN:   ModelCatalog's spec; ModelLocator (a complete copy on disk); MemoryPlan (the GPU limits).
//  OUT:  LiveForgeModel (CraftedRuntime), the forge's model seam over it.
//  PIN:  ONE MODEL, LOADED ONCE. Both of the forge's roles ask it: a designer run's looks and its writing, an engineer
//        run's walk and port, all on the same weights, so nothing is swapped mid-run. `unload` lets it go.
//  PIN:  THE FACTORY IS NAMED, NEVER GUESSED. The spec's loader picks `LLMModelFactory` (`inkling2_loop` is MLXLLM's)
//        or `VLMModelFactory`: Frigate's free `loadModelContainer` tries VLM then LLM and swallows the first error.
//  PIN:  ITS OWN EYES. A look goes to Frigate's `Inkling2OwnVision`, built on the first picture over the weights already
//        loaded (only the checkpoint's 0.64 GB of `model.visual` tensors are read then) and kept while the model is. It
//        reads one picture, bounded to 1540 px by PictureBounds, in 40-pixel tiles with no resize; the ask's system
//        prompt and its words are its question; it answers greedily with thinking off, at most the budget's tokens.
//        The read runs inside the container's `perform`. A deadline cannot stop it part-way: the tokens bound it.
//  PIN:  AN ANSWER, NOT A THOUGHT (`InklingAnswer`). Every text ask tells Inkling's template `reasoning_effort: "none"`
//        and opens its answer's frame. Frigate's InklingStreamAdapter reads the frames; a thought, should one come,
//        arrives as `.reasoning`, which is not the reply.
//  PIN:  UNLOAD FREES. Dropping the container only moves its weights into MLX's buffer cache; `unload` drops it, bumps
//        the epoch (an ask that began before it fails rather than run on a model that is gone) and clears the cache.
//  PIN:  HELD ACTIVITY. Every load and every ask holds a `.userInitiated` activity (GenerationActivity): backgrounded,
//        generation fell from ~22 to 0.4 tok/s.

import CoreGraphics
import CoreImage
import CraftedCore
import Foundation
import FrigateBridge
import MLX
import MLXLLM
import MLXLMCommon
import MLXVLM

/// One ask, as the runtime takes it: no MLX types cross this boundary.
public struct RuntimeAsk: Sendable, Equatable {
    public var system: String
    public var user: String
    public var maxTokens: Int
    public var temperature: Double
    public var seed: UInt64?
    /// A deadline for the whole ask; generation stops at it and the reply says `deadline`.
    public var seconds: Double?

    public init(system: String, user: String, maxTokens: Int, temperature: Double, seed: UInt64? = nil, seconds: Double? = nil) {
        self.system = system; self.user = user; self.maxTokens = maxTokens; self.temperature = temperature
        self.seed = seed; self.seconds = seconds
    }
}

public enum RuntimePicture: Sendable, Equatable {
    case file(URL)
    case png(Data)
}

public struct RuntimeReply: Sendable, Equatable {
    public enum Finish: String, Sendable { case stop, length, deadline }

    public var text: String
    public var finish: Finish
    public var promptTokens: Int
    public var completionTokens: Int
    public var seconds: Double

    public init(text: String, finish: Finish, promptTokens: Int, completionTokens: Int, seconds: Double) {
        self.text = text; self.finish = finish; self.promptTokens = promptTokens
        self.completionTokens = completionTokens; self.seconds = seconds
    }
}

public enum MLXRuntimeError: Error, LocalizedError, Equatable {
    case notInstalled(String)
    case notVision(String)
    case released

    public var errorDescription: String? {
        switch self {
        case .notInstalled(let name): return "\(name) is not on this Mac. Download it in Settings › Models."
        case .notVision(let name): return "\(name) cannot read pictures."
        case .released: return "The model was let go while it was answering."
        }
    }
}

public actor MLXModelRuntime {
    public static let shared = MLXModelRuntime()

    /// The model this runtime loads.
    public nonisolated let spec: ModelSpec
    private let home: ModelHome
    private let plan: MemoryPlan
    private var resident: Resident?
    private var loading: Task<Resident, Error>?
    /// Bumped by every unload: an ask that started under an older epoch is refused when it resumes.
    private var epoch = 0

    /// The loaded model: its folder, how it is told to answer at once (Inkling), and its own eyes once built.
    private struct Resident {
        var container: ModelContainer
        var directory: URL
        var answer: InklingAnswer?
        var eyes: (any OwnVision)?
    }

    public init(spec: ModelSpec = ModelCatalog.inkling2Mini, home: ModelHome = .standard, plan: MemoryPlan = .read()) {
        self.spec = spec
        self.home = home
        self.plan = plan
    }

    /// Whether the model is in memory now, or on its way.
    public func isResident() -> Bool { resident != nil || loading != nil }

    /// Makes the model resident. Slow the first time: tens of seconds.
    public func load() async throws {
        _ = try await loaded()
    }

    /// Lets the model go and gives its memory back to the Mac.
    public func unload() {
        guard resident != nil || loading != nil else { return }
        loading?.cancel()
        loading = nil
        resident = nil
        epoch += 1
        MLX.Memory.clearCache()
    }

    /// A text answer.
    public func text(_ ask: RuntimeAsk) async throws -> RuntimeReply {
        try await GenerationActivity.held {
            let model = try await loaded()
            return try await generate(model, ask, pictures: [])
        }
    }

    /// The model's answer about one picture.
    public func look(_ ask: RuntimeAsk, picture: RuntimePicture) async throws -> RuntimeReply {
        guard spec.eyes != .none else { throw MLXRuntimeError.notVision(spec.name) }
        return try await GenerationActivity.held {
            let image: CGImage
            switch picture {
            case .file(let url): image = try PictureBounds.bounded(file: url)
            case .png(let data): image = try PictureBounds.bounded(data: data)
            }
            let model = try await loaded()
            switch spec.eyes {
            case .ownTower: return try await lookWithOwnTower(model, ask, image: image)
            case .processor: return try await generate(model, ask, pictures: [.ciImage(CIImage(cgImage: image))])
            case .none: throw MLXRuntimeError.notVision(spec.name)
            }
        }
    }

    // MARK: - The model

    private func loaded() async throws -> Resident {
        if let resident { return resident }
        if let loading { return try await loading.value }

        guard let located = ModelLocator.locate(spec, home: home) else { throw MLXRuntimeError.notInstalled(spec.name) }
        let limits = plan.limits(for: spec)
        try MLXStack.configureMemory(cacheLimitMB: limits.cacheMB, memoryLimitMB: limits.memoryMB)
        // The real folder, not a link to it: Frigate's loader enumerates the folder it is handed, and the enumerator
        // does not descend into a symlinked root.
        let directory = located.path.resolvingSymlinksInPath()
        let loader = spec.loader
        let task = Task<Resident, Error> {
            try await GenerationActivity.held {
                let container: ModelContainer
                switch loader {
                case .vlm: container = try await VLMModelFactory.shared.loadContainer(from: directory, using: HubTokenizerLoader())
                case .llm: container = try await LLMModelFactory.shared.loadContainer(from: directory, using: HubTokenizerLoader())
                }
                let answer = await container.perform { context in
                    context.model is Inkling2Model ? InklingAnswer(tokenizer: context.tokenizer) : nil
                }
                return Resident(container: container, directory: directory, answer: answer, eyes: nil)
            }
        }
        let began = epoch
        loading = task
        do {
            let model = try await task.value
            guard epoch == began else { throw MLXRuntimeError.released }
            loading = nil
            resident = model
            return model
        } catch {
            if epoch == began { loading = nil }
            MLX.Memory.clearCache()
            throw error
        }
    }

    // MARK: - Generation

    /// One fresh conversation per ask: one answer must not colour the next.
    private func generate(_ model: Resident, _ ask: RuntimeAsk, pictures: [UserInput.Image]) async throws -> RuntimeReply {
        let began = epoch
        let parameters = GenerateParameters(maxTokens: ask.maxTokens, temperature: Float(ask.temperature), seed: ask.seed)
        let session = ChatSession(model.container, instructions: ask.system.isEmpty ? nil : ask.system,
                                  generateParameters: parameters, components: model.answer?.components ?? .init(),
                                  processing: UserInput.Processing(resize: nil),
                                  additionalContext: model.answer == nil ? nil : InklingAnswer.context)
        let started = Date()
        var text = ""
        var info: GenerateCompletionInfo?
        var finish = RuntimeReply.Finish.stop
        for try await item in session.streamDetails(to: ask.user, images: pictures) {
            try Task.checkCancellation()
            guard epoch == began else { throw MLXRuntimeError.released }
            switch item {
            case .chunk(let chunk): text += chunk
            case .info(let completion): info = completion
            case .toolCall, .rejectedToolCall, .steering: break
            case .reasoning: break  // Thinking is not the reply: only the chunks are.
            }
            if let seconds = ask.seconds, Date().timeIntervalSince(started) > seconds {
                finish = .deadline
                break
            }
        }
        if finish != .deadline, let info, case .length = info.stopReason { finish = .length }
        return RuntimeReply(text: text, finish: finish, promptTokens: info?.promptTokenCount ?? 0,
                            completionTokens: info?.generationTokenCount ?? 0, seconds: Date().timeIntervalSince(started))
    }

    /// The picture read by the vision tower the checkpoint carries, over the weights already loaded.
    private func lookWithOwnTower(_ model: Resident, _ ask: RuntimeAsk, image: CGImage) async throws -> RuntimeReply {
        let began = epoch
        let started = Date()
        let eyes = try await ownEyes(model)
        let question = Self.ownVisionQuestion(system: ask.system, user: ask.user)
        // Preparing the picture touches no model; `read` is the part that runs it.
        let read = try await eyes.reader(image: image, question: question, maxTokens: ask.maxTokens)
        guard epoch == began else { throw MLXRuntimeError.released }
        let text = try await model.container.perform { _ in try read() }
        guard epoch == began else { throw MLXRuntimeError.released }
        let tokenizer = await model.container.tokenizer
        let completion = tokenizer.encode(text: text, addSpecialTokens: false).count
        let prompt = tokenizer.encode(text: question, addSpecialTokens: false).count
            + Self.ownVisionTiles(width: image.width, height: image.height)
        return RuntimeReply(text: text, finish: completion >= ask.maxTokens ? .length : .stop, promptTokens: prompt,
                            completionTokens: completion, seconds: Date().timeIntervalSince(started))
    }

    /// The tower, built once a load from the checkpoint's `model.visual` tensors; nil without them: it cannot see.
    private func ownEyes(_ model: Resident) async throws -> any OwnVision {
        if let eyes = resident?.eyes, resident?.container === model.container { return eyes }
        let directory = model.directory
        let built = try await model.container.perform { context in
            try Inkling2OwnVision.over(context.model, tokenizer: context.tokenizer, directory: directory)
        }
        guard let built else { throw MLXRuntimeError.notVision(spec.name) }
        if resident?.container === model.container { resident?.eyes = built }
        return built
    }

    /// What the tower is asked: the system prompt, then the ask's words. Its template has a user turn and no system.
    static func ownVisionQuestion(system: String, user: String) -> String {
        [system, user].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    /// The image tokens Inkling's tower makes of a picture: one per 40-pixel tile, no resize.
    static func ownVisionTiles(width: Int, height: Int) -> Int { ((width + 39) / 40) * ((height + 39) / 40) }
}
