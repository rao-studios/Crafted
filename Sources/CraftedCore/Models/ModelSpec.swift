//  WHAT: One on-device model Crafted runs: its repository, the commit it is pinned to, how it loads, how it reads a
//        picture, and what it needs of the Mac.
//  OUT:  ModelCatalog (the fixed spec), the model service, the Models page, the onboarding.

import Foundation

public enum ModelKind: String, Codable, Sendable, CaseIterable, Identifiable {
    /// Looks at design pieces with its own vision tower, and reads and writes code: the project walk, the port.
    /// Inkling 2 Mini.
    case inkling

    public var id: String { rawValue }
}

public struct ModelSpec: Codable, Equatable, Sendable, Identifiable {
    /// Which factory loads it. PIN: always named, never guessed: Frigate's free `loadModelContainer` tries the
    /// VLM factory then the LLM one and swallows the first error, and MLXLLM also registers `mistral3` as text-only,
    /// so a failed vision load would come back as a model that ignores pictures.
    public enum Loader: String, Codable, Sendable { case llm, vlm }

    /// How it reads a picture. PIN: named, never guessed, as the loader is.
    public enum Eyes: String, Codable, Sendable {
        /// It cannot: a look is refused.
        case none
        /// Through the VLM processor, the picture in the chat (a `.vlm` model).
        case processor
        /// With the vision tower its own checkpoint carries, over the text model already loaded (Frigate's
        /// `OwnVision`): no second model, and only the tower's tensors are read, on the first picture.
        case ownTower
    }

    public var kind: ModelKind
    /// The Hugging Face repository, "org/name".
    public var id: String
    /// The commit downloads are pinned to.
    public var revision: String
    public var name: String
    public var publisher: String
    public var modelType: String
    public var loader: Loader
    public var eyes: Eyes
    public var downloadBytes: Int64
    public var fileCount: Int
    public var minimumMemoryGB: Int
    public var contextWindow: Int
    public var quantization: String
    public var license: String
    public var summary: String

    public init(kind: ModelKind, id: String, revision: String, name: String, publisher: String, modelType: String,
                loader: Loader, eyes: Eyes, downloadBytes: Int64, fileCount: Int, minimumMemoryGB: Int, contextWindow: Int,
                quantization: String, license: String, summary: String) {
        self.kind = kind; self.id = id; self.revision = revision; self.name = name; self.publisher = publisher
        self.modelType = modelType; self.loader = loader; self.eyes = eyes; self.downloadBytes = downloadBytes
        self.fileCount = fileCount; self.minimumMemoryGB = minimumMemoryGB; self.contextWindow = contextWindow
        self.quantization = quantization; self.license = license; self.summary = summary
    }

    public var cardURL: URL { URL(string: "https://huggingface.co/\(id)")! }
    public var sizeGB: Double { Double(downloadBytes) / 1_000_000_000 }
    /// The folder name under the model home: "Inkling-2-Mini".
    public var folderName: String { String(id.split(separator: "/").last ?? Substring(id)) }
    public var organisation: String { String(id.split(separator: "/").first ?? "") }
    public var shortRevision: String { String(revision.prefix(8)) }
}
