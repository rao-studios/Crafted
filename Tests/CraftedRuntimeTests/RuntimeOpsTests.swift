//  WHAT: The runtime services' transitions as values: each service's `apply`, the model queue's adoption, a run's
//        events folded into its state, an answer's immediate effect, the listing's edited marks. No Granite, no disk,
//        no model.

import CraftedCore
import CraftedForge
@testable import CraftedRuntime
import Foundation
import Testing

@Suite struct ModelOpsTests {
    private func state(installed: Bool = false, physicalGB: Int = 128, free: Int64? = 500_000_000_000) -> ModelService.Center.State {
        var state = ModelService.Center.State()
        state.statuses = [installed ? ModelStatus(kind: .inkling, installed: true, path: "/m/i") : .missing(.inkling)]
        state.fit = MachineFit(physicalGB: physicalGB, freeDiskBytes: free)
        return state
    }

    @Test func theCatalogIsOneCard() {
        let s = ModelService.Center.State()
        #expect(s.statuses.map(\.kind) == [.inkling])
        #expect(!s.isReady)
        #expect(s.status(.inkling).spec == ModelCatalog.inkling2Mini)
        #expect(s.status(.inkling).remainingBytes == ModelCatalog.inkling2Mini.downloadBytes)
    }

    @Test func aRequestStartsTheDownload() {
        var s = state()
        let run = UUID()
        ModelOps.request([.inkling], run: run, allowLowMemory: false, in: &s)
        #expect(s.downloading == ModelDownload(kind: .inkling, fraction: 0))
        #expect(s.downloadRun == run)
        #expect(s.queue.isEmpty)
    }

    @Test func aSecondRequestStartsNothingMore() {
        var s = state()
        let first = UUID()
        ModelOps.request([.inkling], run: first, allowLowMemory: false, in: &s)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &s)
        #expect(s.downloadRun == first)
        #expect(s.downloading?.kind == .inkling)
        #expect(s.queue.isEmpty, "the model downloading is not queued again")
    }

    @Test func anInstalledModelIsNeverQueued() {
        var s = state(installed: true)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &s)
        #expect(s.downloading == nil && s.downloadRun == nil && s.queue.isEmpty)
        #expect(s.isReady)
    }

    @Test func aSmallMacIsRefusedUnlessAllowed() {
        var s = state(physicalGB: 24)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &s)
        #expect(s.downloading == nil)
        #expect(s.problem?.contains("32 GB") == true)
        #expect(s.problem?.contains("Inkling 2 Mini") == true)
        var allowed = state(physicalGB: 24)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: true, in: &allowed)
        #expect(allowed.downloading?.kind == .inkling)
        var enough = state(physicalGB: 32)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &enough)
        #expect(enough.downloading?.kind == .inkling, "a 32 GB Mac is enough")
    }

    @Test func aFullDiskIsRefused() {
        var s = state(free: 15_000_000_000)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &s)
        #expect(s.downloading == nil)
        #expect(s.problem?.hasPrefix("Inkling 2 Mini: Needs") == true)
    }

    @Test func theEndOfAnotherRunIsIgnoredAndTheEndOfThisOneFreesTheSlot() {
        var s = state()
        let run = UUID()
        ModelOps.request([.inkling], run: run, allowLowMemory: false, in: &s)
        ModelOps.apply(.downloadEnded(run: UUID()), to: &s)
        #expect(s.downloading != nil)
        ModelOps.apply(.downloadEnded(run: run), to: &s)
        #expect(s.downloading == nil && s.downloadRun == nil)
        // The empty request the end sends finds nothing queued.
        ModelOps.request([], run: UUID(), allowLowMemory: false, in: &s)
        #expect(s.downloading == nil && s.downloadRun == nil)
    }

    @Test func progressOnlyMovesADownloadInFlight() {
        var s = state()
        ModelOps.apply(.progress(.inkling, 0.5), to: &s)
        #expect(s.downloading == nil)
        ModelOps.request([.inkling], run: UUID(), allowLowMemory: false, in: &s)
        ModelOps.apply(.progress(.inkling, 0.5), to: &s)
        #expect(s.downloading?.fraction == 0.5)
        ModelOps.apply(.progress(.inkling, 2), to: &s)
        #expect(s.downloading?.fraction == 1)
    }

    @Test func aReadDropsWhatIsNowOnDiskFromTheQueue() {
        var s = state()
        s.queue = [.inkling]
        ModelOps.apply(.read([ModelStatus(kind: .inkling, installed: true)], MachineFit(physicalGB: 128, freeDiskBytes: nil)), to: &s)
        #expect(s.queue.isEmpty && s.isReady && s.hasRead)
    }
}

@Suite struct ForgeOpsTests {
    let stages = [
        ForgeStage(id: "walk", title: "Walking", part: .analysis, weight: 1),
        ForgeStage(id: "interpret", title: "Interpreting", part: .analysis, weight: 1),
        ForgeStage(id: "port", title: "Porting", part: .generation, weight: 2),
    ]

    private func folded(_ events: [ForgeEvent]) -> LiveRun {
        var state = ForgeService.Center.State()
        ForgeOps.apply(.began(id: "g", role: .engineer), to: &state)
        for event in events { ForgeOps.apply(.event(id: "g", event), to: &state) }
        return state.run!
    }

    @Test func aRunIsAFoldOfItsEvents() {
        let card = InterpretationCard(id: 0, archetype: .whole, name: "Units", word: "units", summary: "", commands: [])
        var run = folded([.stages(stages), .stageStarted("walk"), .stageFinished("walk", summary: "12 files"),
                          .stageStarted("interpret"), .interpretations(round: 0, cards: [card])])
        #expect(run.phase == .choosing)
        #expect(run.cards.count == 1)
        #expect(run.summaries["walk"] == "12 files")
        #expect(abs(run.fraction - 0.25) < 0.0001)
        ForgeOps.answered(.choose(0), in: &run)
        #expect(run.phase == .generating)
    }

    @Test func aGenerationStageMovesThePhaseOn() {
        let run = folded([.stages(stages), .stageStarted("port")])
        #expect(run.phase == .generating)
        #expect(run.stageStarted != nil)
    }

    @Test func completionIsDoneAndWhole() {
        let report = PackageReport(package: URL(fileURLWithPath: "/tmp/p"), identity: AgentIdentity.derive(display: "Units"),
                                   fileCount: 3, gates: [], built: false)
        let run = folded([.stages(stages), .stageStarted("walk"), .completed(report)])
        #expect(run.phase == .done && run.fraction == 1 && run.report == report && run.ended != nil)
    }

    @Test func aStreamThatEndsWithoutSayingHowIsAnInterruption() {
        var state = ForgeService.Center.State()
        ForgeOps.apply(.began(id: "g", role: .designer), to: &state)
        ForgeOps.apply(.event(id: "g", .stages(stages)), to: &state)
        ForgeOps.apply(.ended(id: "g"), to: &state)
        #expect(state.run?.phase == .cancelled)
        #expect(!state.isBusy)
    }

    @Test func anotherRunsEventIsDropped() {
        var state = ForgeService.Center.State()
        ForgeOps.apply(.began(id: "g", role: .designer), to: &state)
        ForgeOps.apply(.event(id: "other", .failed(ForgeFailure(reason: "no"))), to: &state)
        #expect(state.run?.phase == .analysing)
    }

    @Test func answeringAQuestionClearsItAtOnce() {
        let decision = Decision(id: "fonts", kind: .fontRights, question: "?", options: [], defaultOption: "keep")
        var run = folded([.stages(stages), .decision(decision)])
        #expect(run.decision == decision)
        ForgeOps.answered(.decide("fonts", DecisionAnswer(option: "keep")), in: &run)
        #expect(run.decision == nil)
    }

    @Test func aStartFailureClearsOnlyItsOwnAdoption() {
        var state = ForgeService.Center.State()
        let mine = UUID()
        state.starting = mine
        ForgeOps.apply(.startFailed(request: UUID(), "other"), to: &state)
        #expect(state.starting == mine)
        ForgeOps.apply(.startFailed(request: mine, "mine"), to: &state)
        #expect(state.starting == nil && state.problem == "mine")
    }

    @Test func anExportEndsItsSlot() {
        var state = ForgeService.Center.State()
        state.exporting = "g"
        state.exportRequest = UUID()
        ForgeOps.apply(.exported(id: "g", ExportOutcome(archive: "/tmp/a.zip", report: nil, failure: nil)), to: &state)
        #expect(state.exporting == nil && state.exportRequest == nil && state.exports["g"]?.archive == "/tmp/a.zip")
    }
}

@Suite struct LibraryOpsTests {
    @Test func aSaveMarksWhatChanged() {
        let saved = AgentListing(name: "Units", word: "units", tagline: "Converts.")
        var draft = saved
        draft.tagline = "Converts units."
        let marked = LibraryOps.marking(draft, against: saved)
        #expect(marked.edited == [.tagline])
    }

    @Test func oneEntryReplacesItsGenerationAndAGoneOneLeaves() {
        var state = LibraryService.Center.State()
        let generation = Generation(id: "a", role: .engineer, source: "/tmp/a")
        LibraryOps.apply(.one(id: "a", LibraryOps.Entry(generation: generation, listing: nil, icon: "/tmp/a/icon.png")), to: &state)
        #expect(state.generations.map(\.id) == ["a"] && state.icons["a"] == "/tmp/a/icon.png")
        LibraryOps.apply(.one(id: "a", nil), to: &state)
        #expect(state.generations.isEmpty && state.icons["a"] == nil)
    }
}

@Suite struct PreferencesOpsTests {
    @Test func theCreditIsNilWhenBlank() {
        var state = PreferencesService.Center.State()
        PreferencesOps.apply(.creditName("  "), to: &state)
        PreferencesOps.apply(.role(.designer), to: &state)
        #expect(state.credit == nil && state.role == .designer)
    }
}
