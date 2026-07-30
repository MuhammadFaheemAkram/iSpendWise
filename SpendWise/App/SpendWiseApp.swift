//
//  SpendWiseApp.swift
//  SpendWise
//
//  Created by BitFuse on 30/07/2026.
//

import SwiftUI
import SwiftData

@main
struct SpendWiseApp: App {
    /// The composition root, created once and shared through the environment.
    @State private var environment = AppEnvironment.live()
    @State private var router = Router()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(environment)
                .environment(router)
                .modelContainer(environment.modelContainer)
                .preferredColorScheme(environment.settingsStore.appearance.colorScheme)
                .task {
                    // Seed demo data into SwiftData on first launch.
                    try? await environment.seedDataUseCase.seedIfNeeded()
                }
        }
    }
}
