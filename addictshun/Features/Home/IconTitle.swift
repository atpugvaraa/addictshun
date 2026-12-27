//
//  IconTitle.swift
//  addictshun
//

import SwiftUI

/// The home title. Tap it to switch the app icon.
struct IconTitle: View {
    @State private var iconName = UIApplication.shared.alternateIconName

    var body: some View {
        Menu {
            Picker("App icon", selection: $iconName) {
                Text("the name").tag(String?.none)
                Text("pruned").tag(String?.some("PrunedIcon"))
            }
        } label: {
            Text("addictshun")
                .font(.signage(20, relativeTo: .headline))
                .foregroundStyle(Color.paper)
        }
        .accessibilityHint("Changes the app icon")
        .onChange(of: iconName) { _, name in
            guard name != UIApplication.shared.alternateIconName else { return }
            Task {
                do {
                    try await UIApplication.shared.setAlternateIconName(name)
                } catch {
                    iconName = UIApplication.shared.alternateIconName
                }
            }
        }
    }
}
