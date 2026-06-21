//
//  SampleModularArchitectureApp.swift
//  SampleModularArchitecture
//
//  Created by vickyir on 22/06/26.
//

import SwiftUI

// ── Import ALL feature modules ──
import CockpitModule
import FlightMapModule

// ── Import Core packages needed for setup ──
import CoreNavigation
import ECSKit
import NetworkKit
import SharedModel

// MARK: - AeroSim app
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// The App layer is the ONLY place that knows about ALL modules.
// It's the "wiring" layer — it creates dependencies, injects
// them into features, and registers ECS systems.
//
// Think of it as the root of a tree:
//
//   App (knows everything)
//   ├── CockpitModule (knows DesignSystem + Core)
//   ├── FlightMapModule (knows DesignSystem + Core)
//   ├── DesignSystem (knows SharedModel)
//   └── Core packages (know only each other)
//
// No other layer imports the App. Dependencies flow DOWNWARD.
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

@main
struct SampleModularArchitectureApp: App {
    // ── Shared dependencies (created once, injected everywhere) ──
    @StateObject private var router = Router()
    
    // The telemetry bridge connects ECS (90Hz) to SwiftUI (15Hz)
    @StateObject private var telemetryBridge = TelemetryBridge()
    
    init() {
        // ★ Register all ECS systems at app startup ★
        // Systems won't run until registered.
        // This is the only place where registration happens.
        EntityFactory.registerAllSystems()
    }
    
    var body: some Scene {
        // ── Main window (2D SwiftUI) ──
        WindowGroup {
            ContentView()
                .environmentObject(router)
                .environmentObject(telemetryBridge)
        }
        
        // ── Immersive space (3D RealityKit) ──
        // Opened via openImmersiveSpace(id:)
        ImmersiveSpace(id: ImmersiveSpaceID.cockpit3D) {
            // In production, pass actual aircraft data
            let sampleAircraft = Aircraft(
                id: "a320-demo",
                name: "Airbus A320",
                type: .narrowBody,
                specs: AircraftSpecs(
                    maxAltitudeFeet: 39_000,
                    maxSpeedKnots: 487,
                    emptyWeightKg: 42_600,
                    maxTakeoffWeightKg: 78_000,
                    wingAreaSqM: 122.6,
                    engineCount: 2
                )
            )
            
            CockpitImmersiveView(
                aircraft: sampleAircraft,
                viewModel: makeCockpitViewModel()
            )
        }
    }
    
    // MARK: - Dependency factory
    
    /// Creates a CockpitViewModel with all dependencies injected.
    /// This is the App layer's job — assembling dependencies.
    private func makeCockpitViewModel() -> CockpitViewModel {
        // In production, use real APIClient + WeatherService.
        // For demo, use the mock.
        let weatherService = MockWeatherService()
        
        return CockpitViewModel(
            weatherService: weatherService,
            router: router,
            telemetryBridge: telemetryBridge
        )
    }
}
