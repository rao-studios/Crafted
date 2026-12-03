//  WHAT: The catalog offers one model, Inkling 2 Mini, pinned to a commit of Rao Studios' mirror, loaded as a language
//        model that reads pictures with its own tower; the gate opens on it and a role.

@testable import CraftedCore
import XCTest

final class ModelCatalogTests: XCTestCase {
    func testTheCatalogIsInklingAlone() {
        let inkling = ModelCatalog.inkling2Mini
        XCTAssertEqual(ModelCatalog.all, [inkling])
        XCTAssertEqual(ModelKind.allCases, [.inkling])
        XCTAssertEqual(ModelCatalog.spec(.inkling), inkling)
        XCTAssertEqual(inkling.id, "rao-studios/Inkling-2-Mini")
        XCTAssertEqual(inkling.organisation, "rao-studios")
        XCTAssertEqual(inkling.folderName, "Inkling-2-Mini")
        XCTAssertEqual(inkling.revision.count, 40)
        XCTAssertTrue(inkling.revision.allSatisfy(\.isHexDigit))
        XCTAssertEqual(inkling.shortRevision, "82141c18")
        XCTAssertEqual(inkling.cardURL.absoluteString, "https://huggingface.co/rao-studios/Inkling-2-Mini")
    }

    func testItLoadsAsALanguageModelAndSeesWithItsOwnTower() {
        let inkling = ModelCatalog.inkling2Mini
        XCTAssertEqual(inkling.modelType, "inkling2_loop")
        XCTAssertEqual(inkling.loader, .llm, "inkling2_loop is MLXLLM's: the VLM factory does not build it")
        XCTAssertEqual(inkling.eyes, .ownTower, "no second model reads the pictures")
    }

    func testWhatItAsksOfTheMac() {
        XCTAssertEqual(ModelCatalog.minimumMemoryGB, 32)
        XCTAssertEqual(ModelCatalog.totalDownloadBytes, 19_552_330_598)
        XCTAssertEqual(String(format: "%.1f", ModelCatalog.inkling2Mini.sizeGB), "19.6")
        let small = MachineFit(physicalGB: 24, freeDiskBytes: nil)
        XCTAssertEqual(small.memoryShortfall(for: ModelCatalog.inkling2Mini),
                       "Inkling 2 Mini needs a Mac with 32 GB of memory. This Mac has 24 GB.")
        XCTAssertNil(small.memoryShortfall(for: ModelCatalog.inkling2Mini, allowLow: true))
        XCTAssertNil(MachineFit(physicalGB: 32, freeDiskBytes: nil).memoryShortfall(for: ModelCatalog.inkling2Mini))
    }

    func testNoModelBeforeItIsOffered() {
        for spec in ModelCatalog.all {
            XCTAssertFalse(spec.id.localizedCaseInsensitiveContains("qwen"), spec.id)
            XCTAssertFalse(spec.id.localizedCaseInsensitiveContains("mistral"), spec.id)
        }
    }

    func testTheGateWantsTheModelAndARole() {
        XCTAssertTrue(ModelReadiness.evaluate(model: true, role: .designer).isReady)
        XCTAssertEqual(ModelReadiness.evaluate(model: false, role: .engineer).gaps, [.model])
        XCTAssertEqual(ModelReadiness.evaluate(model: true, role: nil).gaps, [.role])
        let neither = ModelReadiness.evaluate(model: false, role: nil)
        XCTAssertEqual(neither.gaps, [.model, .role])
        XCTAssertFalse(neither.modelReady)
    }
}
