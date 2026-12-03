//  WHAT: Inkling-2 told to answer at once. Its template hears `reasoning_effort: "none"`, and the first two tokens it
//        samples are held to its answer's opening (`<|message_model|><|content_text|>`), so the reply is the answer
//        from its first word. Frigate's InklingStreamAdapter reads the frames, chosen by MLXLMCommon from the model's
//        own `.inkling` format: a thought would come out as `.reasoning` (never the reply), the answer as chunks, and the
//        reply ends on `<|content_model_end_sampling|>`, the checkpoint's end-of-sequence token.
//  IN:   The resident model's tokenizer.
//  OUT:  MLXModelRuntime: the template's context and the generation's components for every text ask.
//  PIN:  "NONE" ALONE IS NOT ENOUGH (Craft, 2026-11-23; Adverb's InklingFrames keeps the same rule). Told "none",
//        Inkling still thinks unless its answer's frame is opened for it. Adverb opens it at the end of the prompt it
//        renders itself; here ChatSession renders the prompt, so the frame is opened as the first two tokens sampled.
//        They reach the stream adapter as the model's own: a header, then the answer.
//  PIN:  THINKING OFF, ALWAYS. Every ask the forge makes wants an answer (JSON, a style document, one Swift function)
//        within a budget a thought would spend; the models Crafted ran before did not think either.
//  PIN:  NOTHING FOR A MODEL THAT IS NOT INKLING: nil without its markers, and the ask runs as any other.

import MLX
import MLXLMCommon

struct InklingAnswer: Sendable {
    /// What its template is told: the word of its `effort_map` for no thought.
    static let context: [String: any Sendable] = ["reasoning_effort": "none"]

    /// `<|message_model|>`, `<|content_text|>`: the answer's frame, opened.
    let opening: [Int]

    /// Nil when the tokenizer is not Inkling's.
    init?(tokenizer: any Tokenizer) {
        guard let message = tokenizer.convertTokenToId("<|message_model|>"),
              let text = tokenizer.convertTokenToId("<|content_text|>"), message != text
        else { return nil }
        opening = [message, text]
    }

    init(opening: [Int]) { self.opening = opening }

    /// A fresh processor for every generation: it counts the tokens sampled so far.
    var components: GenerationComponents {
        let opening = opening
        return GenerationComponents(logitProcessorFactory: { OpeningProcessor(opening: opening) })
    }
}

/// Holds the first tokens sampled to `opening`, one a step, then lets the model choose. It runs after the penalty
/// processor (GenerationComponents composes it last), so nothing puts another token back.
struct OpeningProcessor: LogitProcessor {
    let opening: [Int]
    private(set) var sampled = 0

    init(opening: [Int]) { self.opening = opening }

    /// The token the step after `sampled` tokens is held to, or nil once the opening is written.
    static func held(_ opening: [Int], after sampled: Int) -> Int? {
        sampled >= 0 && sampled < opening.count ? opening[sampled] : nil
    }

    mutating func prompt(_ prompt: MLXArray) { sampled = 0 }

    /// Every other token at -inf, so any sampler, greedy or not, can take only the held one.
    func process(logits: MLXArray) -> MLXArray {
        let vocabulary = logits.dim(-1)
        guard let token = Self.held(opening, after: sampled), token < vocabulary else { return logits }
        let held = MLXArray.arange(vocabulary, dtype: .int32) .== MLXArray(Int32(token))
        return which(held, logits, MLXArray(-Float.infinity).asType(logits.dtype))
    }

    mutating func didSample(token: MLXArray) { sampled += 1 }
}
