//  WHAT: The forge's model seam over the on-device runtime: Inkling 2 Mini, serving both roles.
//  IN:   MLXModelRuntime (CraftedMLX), the only place Frigate is named.
//  OUT:  The Forge, when CRAFTED_MODELS is not `scripted` (CraftedRuntimeRoot.forgeModel).
//  PIN:  BOTH ROLES ARE ONE MODEL. `coder` asks Inkling in text; `vision` shows it a picture, which it reads with the
//        tower its own checkpoint carries. Once it is loaded, either role is resident: `prepare` loads it the first
//        time and never again in a run, and `release` frees it so the weights really leave memory.

import CraftedCore
import CraftedForge
import CraftedMLX
import Foundation

public struct LiveForgeModel: ForgeModel {
    let runtime: MLXModelRuntime

    public init(runtime: MLXModelRuntime = .shared) {
        self.runtime = runtime
    }

    public func isResident(_ role: ForgeModelRole) async -> Bool {
        await runtime.isResident()
    }

    public func prepare(_ role: ForgeModelRole) async throws {
        try await runtime.load()
    }

    public func release() async {
        await runtime.unload()
    }

    public func text(_ role: ForgeModelRole, _ prompt: ModelPrompt, _ budget: ModelBudget) async throws -> ModelReply {
        Self.reply(try await runtime.text(Self.ask(prompt, budget)))
    }

    public func look(_ prompt: ModelPrompt, image: ModelImage, _ budget: ModelBudget) async throws -> ModelReply {
        let picture: RuntimePicture
        switch image {
        case .file(let url): picture = .file(url)
        case .png(let data): picture = .png(data)
        }
        return Self.reply(try await runtime.look(Self.ask(prompt, budget), picture: picture))
    }

    static func ask(_ prompt: ModelPrompt, _ budget: ModelBudget) -> RuntimeAsk {
        RuntimeAsk(system: prompt.system, user: prompt.user, maxTokens: budget.maxTokens, temperature: budget.temperature,
                   seed: budget.seed, seconds: budget.seconds)
    }

    static func reply(_ reply: RuntimeReply) -> ModelReply {
        let finish: ModelReply.Finish
        switch reply.finish {
        case .stop: finish = .stop
        case .length: finish = .length
        case .deadline: finish = .deadline
        }
        return ModelReply(text: reply.text, finish: finish, promptTokens: reply.promptTokens,
                          completionTokens: reply.completionTokens, seconds: reply.seconds)
    }
}
