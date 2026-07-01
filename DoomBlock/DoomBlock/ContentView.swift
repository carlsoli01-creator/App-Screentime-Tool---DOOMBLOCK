import FamilyControls
import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var manager: ScreenTimeManager
    @State private var isPickerPresented = false
    @State private var isConfirmingUnblock = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                header

                switch manager.authorizationStatus {
                case .approved:
                    blockingControls
                case .denied:
                    deniedState
                case .notDetermined:
                    requestState
                @unknown default:
                    requestState
                }

                Spacer()
            }
            .padding()
            .navigationTitle("DoomBlock")
        }
        .task {
            if manager.authorizationStatus == .notDetermined {
                await manager.requestAuthorization()
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 48))
                .foregroundStyle(.red)
            Text("Block distracting apps for good.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 24)
    }

    private var requestState: some View {
        VStack(spacing: 12) {
            Text("DoomBlock needs Screen Time permission to block apps.")
                .multilineTextAlignment(.center)
            Button("Grant Permission") {
                Task { await manager.requestAuthorization() }
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var deniedState: some View {
        VStack(spacing: 12) {
            Text("Screen Time permission was denied. Enable it in Settings → Screen Time → DoomBlock to use blocking.")
                .multilineTextAlignment(.center)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.bordered)
        }
    }

    private var blockingControls: some View {
        VStack(spacing: 20) {
            Button {
                isPickerPresented = true
            } label: {
                Label("Select Apps to Block", systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
            .familyActivityPicker(isPresented: $isPickerPresented, selection: $manager.selection)

            if manager.hasBlockedItems {
                blockedList

                Button(role: .destructive) {
                    isConfirmingUnblock = true
                } label: {
                    Text("Unblock Everything")
                }
                .buttonStyle(.bordered)
                .confirmationDialog(
                    "Remove all blocks?",
                    isPresented: $isConfirmingUnblock,
                    titleVisibility: .visible
                ) {
                    Button("Unblock Everything", role: .destructive) {
                        manager.unblockEverything()
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("These apps will be usable again immediately.")
                }
            } else {
                Text("No apps blocked yet. Tap above to pick apps or categories to block permanently.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var blockedList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Blocked (\(manager.blockedItemCount))")
                .font(.headline)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(manager.selection.applicationTokens), id: \.self) { token in
                        Label(token)
                    }
                    ForEach(Array(manager.selection.categoryTokens), id: \.self) { token in
                        Label(token)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 220)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
