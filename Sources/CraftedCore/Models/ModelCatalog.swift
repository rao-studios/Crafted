//  WHAT: The model Crafted runs, spelled once. Inkling 2 Mini looks at a designer's pieces with the vision tower its own
//        checkpoint carries, walks a project and writes the port: one model, loaded once for a whole run.
//  PIN:  ONE MODEL FOR EVERYTHING (the person's choice, 2026-12-03, as Adverb's). No second model is offered for the
//        pictures: Inkling reads them itself. Ministral 3 8B (the vision model) and Qwen3-Coder-Next 48B (the coder)
//        stay published on rao-studios and are not listed here.
//  PIN:  EASY TO GROW. Another model, a smaller one for a smaller Mac, is one more spec here and a case in `ModelKind`;
//        nothing else names a repository.
//  PIN:  Pin and size from the Hub API (2026-12-03): the commit Craft and Adverb pin, so a copy either app downloaded is
//        found on disk and never fetched twice (the model home is shared, ~/.rao/models). The size is the files
//        ModelDownloader's patterns fetch (eight of them), the tower's 0.64 GB of `model.visual` tensors among them.

import Foundation

public enum ModelCatalog {
    /// Thinking Machines Lab's Inkling-2-Mini: 26.4B parameters, 3.4B active (8 of 128 experts), its middle 12 of 24
    /// layers read three times, a 1M-token context. Craft's mirror of `thinkingmachines/Inkling-2-Mini@ed40e7da`, the
    /// shard byte for byte as published (NVFP4 and MXFP8 experts, BF16 elsewhere), without the multi-token-prediction
    /// head. It loads as a language model (`inkling2_loop` is MLXLLM's) and reads a picture with Frigate's
    /// `Inkling2OwnVision` over the weights already loaded.
    public static let inkling2Mini = ModelSpec(
        kind: .inkling,
        id: "rao-studios/Inkling-2-Mini",
        revision: "82141c1899c282ec91573f0a8dc5f2a07410d75b",
        name: "Inkling 2 Mini",
        publisher: "Thinking Machines Lab · Rao Studios mirror",
        modelType: "inkling2_loop",
        loader: .llm,
        eyes: .ownTower,
        downloadBytes: 19_552_330_598,
        fileCount: 8,
        minimumMemoryGB: 32,
        contextWindow: 1_048_576,
        quantization: "NVFP4 and MXFP8 experts",
        license: "Apache-2.0",
        summary: "Looks at a designer's pieces one at a time with its own vision tower, walks a whole project into use cases, offers three agents it could become, and ports the chosen one to Swift, compiling and testing as it goes."
    )

    /// Every model Crafted offers, in download order: Inkling 2 Mini alone.
    public static let all: [ModelSpec] = [inkling2Mini]

    public static func spec(_ kind: ModelKind) -> ModelSpec {
        switch kind {
        case .inkling: return inkling2Mini
        }
    }

    public static var totalDownloadBytes: Int64 { all.reduce(0) { $0 + $1.downloadBytes } }
    /// The Mac this needs: the largest floor in the catalog.
    public static var minimumMemoryGB: Int { all.map(\.minimumMemoryGB).max() ?? 0 }
}
