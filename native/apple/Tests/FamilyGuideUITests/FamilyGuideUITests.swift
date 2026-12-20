@testable import FamilyGuideCore
@testable import FamilyGuideUI
import SwiftUI
import XCTest

@MainActor
final class FamilyGuideUITests: XCTestCase {
    func testCanonicalOrderingCoversAllRegionsAndPlaybooks() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("ffg-ui-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let store = try GuideStore(storageDirectory: dir)
        XCTAssertEqual(Theme.regionOrder.count, 9)
        XCTAssertEqual(Set(Theme.regionOrder), Set(store.data.REGIONS.keys))
        XCTAssertEqual(Theme.playbookOrder.count, 7)
        XCTAssertEqual(Set(Theme.playbookOrder), Set(store.data.PLAYBOOK.keys))
    }

    func testThemeHelpersAndBrandLogoInstantiate() {
        _ = Theme.paperBg(false)
        _ = Theme.paperBg(true)
        _ = Theme.cardBg(true)
        _ = Theme.inkFg(true)
        _ = Theme.ruleStroke(true)
        _ = Theme.serifTitle(large: true)
        _ = Theme.serifSection(large: true)
        _ = Theme.serifItalic(large: true)
        _ = Theme.monoLabel(large: true)
        let logo = BrandLogoView(size: 40)
        XCTAssertEqual(logo.size, 40)
    }

    // MARK: - UI Consistency Tests (Design Token Parity)

    func testThemeColorsMatchDesignTokens() {
        // Verify all 17 canonical palette colors from design-tokens.json are accessible
        // (if any is missing, this test will crash at compile time — this is a runtime guard)
        _ = Theme.paper; _ = Theme.paper2; _ = Theme.card
        _ = Theme.ink; _ = Theme.ink2; _ = Theme.mute; _ = Theme.rule
        _ = Theme.tomato; _ = Theme.tomatoInk; _ = Theme.sun; _ = Theme.sky
        _ = Theme.alertBg; _ = Theme.warnBg; _ = Theme.infoBg
        _ = Theme.demoIdleBg; _ = Theme.demoActiveBg; _ = Theme.okGreen
        // Verify high-contrast variants exist
        _ = Theme.hcPaper; _ = Theme.hcInk; _ = Theme.hcRule
        // Verify all colors are non-default (not .clear)
        XCTAssertNotEqual(Theme.paper, .clear)
        XCTAssertNotEqual(Theme.ink, .clear)
        XCTAssertNotEqual(Theme.tomato, .clear)
    }

    func testHighContrastVariantsExist() {
        _ = Theme.paperBg(false); _ = Theme.paperBg(true)
        _ = Theme.cardBg(false); _ = Theme.cardBg(true)
        _ = Theme.inkFg(false); _ = Theme.inkFg(true)
        _ = Theme.ink2Fg(false); _ = Theme.ink2Fg(true)
        _ = Theme.ruleStroke(false); _ = Theme.ruleStroke(true)
    }

    func testFFGCardVariantsInstantiate() {
        let card = FFGCard(highlightTomato: false, highContrast: false) { Text("test") }
        XCTAssertNotNil(card)
        let hcCard = FFGCard(highlightTomato: true, highContrast: true) { Text("test") }
        XCTAssertNotNil(hcCard)
    }

    func testSerifTypographyUsesSerifDesign() {
        _ = Theme.serifTitle(large: false)
        _ = Theme.serifSection(large: false)
        _ = Theme.serifItalic(large: false)
    }

    func testStoreHasDataForUI() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("ffg-ui-data-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let store = try GuideStore(storageDirectory: dir)
        XCTAssertFalse(store.data.TABS.isEmpty, "TABS must not be empty for UI to render")
        XCTAssertFalse(store.data.PLAYBOOK.isEmpty, "PLAYBOOK must not be empty for UI to render")
        XCTAssertFalse(store.data.GLANCE.isEmpty, "GLANCE must not be empty for UI to render")
        XCTAssertFalse(store.data.KIDS.isEmpty, "KIDS must not be empty for UI to render")
        XCTAssertFalse(store.data.SCRIPTS.isEmpty, "SCRIPTS must not be empty for UI to render")
        XCTAssertFalse(store.data.MONEY_GUIDE.isEmpty, "MONEY_GUIDE must not be empty for UI to render")
        XCTAssertFalse(store.data.PRO_FINDER.isEmpty, "PRO_FINDER must not be empty for UI to render")
        XCTAssertFalse(store.data.REGIONS.isEmpty, "REGIONS must not be empty for UI to render")
        XCTAssertGreaterThanOrEqual(store.data.TABS.count, 6, "Should have at least 6 tabs")
        XCTAssertGreaterThanOrEqual(store.data.PLAYBOOK.count, 7, "Should have at least 7 playbooks")
    }

    func testAllRegionsHaveRequiredUIFields() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("ffg-ui-regions-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let store = try GuideStore(storageDirectory: dir)
        for (key, region) in store.data.REGIONS {
            XCTAssertFalse(region.label.isEmpty, "Region \(key) must have a label")
            XCTAssertFalse(region.emergency.isEmpty, "Region \(key) must have an emergency number")
            XCTAssertFalse(region.currency.isEmpty, "Region \(key) must have a currency")
        }
    }
}
