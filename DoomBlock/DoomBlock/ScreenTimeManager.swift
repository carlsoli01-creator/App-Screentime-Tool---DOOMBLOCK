import Combine
import FamilyControls
import ManagedSettings

/// Owns Screen Time authorization state and the persistent app/category
/// shield. Applying a shield here is not tied to the app being open —
/// once `applyShield()` runs, iOS enforces the block at the OS level
/// until the selection is cleared, so blocks survive relaunches and
/// reboots ("permanent" in the screen-time-blocker sense).
@MainActor
final class ScreenTimeManager: ObservableObject {
    static let appGroupID = "group.com.doomblock.shared"
    private static let selectionKey = "DoomBlock.selection"

    private let store = ManagedSettingsStore(named: ManagedSettingsStore.Name("DoomBlockStore"))
    private let center = AuthorizationCenter.shared

    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var selection: FamilyActivitySelection {
        didSet { persistSelection() }
    }

    init() {
        selection = Self.loadSelection()
        authorizationStatus = center.authorizationStatus
        applyShield()
    }

    func requestAuthorization() async {
        do {
            try await center.requestAuthorization(for: .individual)
        } catch {
            print("DoomBlock: Screen Time authorization failed: \(error)")
        }
        authorizationStatus = center.authorizationStatus
    }

    var blockedItemCount: Int {
        selection.applicationTokens.count + selection.categoryTokens.count
    }

    var hasBlockedItems: Bool {
        !selection.applicationTokens.isEmpty || !selection.categoryTokens.isEmpty
    }

    /// Pushes the current selection to iOS as an always-on shield.
    func applyShield() {
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        store.shield.webDomainCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
    }

    func unblockEverything() {
        selection = FamilyActivitySelection()
    }

    private func persistSelection() {
        applyShield()
        guard let data = try? JSONEncoder().encode(selection) else { return }
        UserDefaults(suiteName: Self.appGroupID)?.set(data, forKey: Self.selectionKey)
    }

    private static func loadSelection() -> FamilyActivitySelection {
        guard
            let data = UserDefaults(suiteName: appGroupID)?.data(forKey: selectionKey),
            let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else {
            return FamilyActivitySelection()
        }
        return decoded
    }
}
