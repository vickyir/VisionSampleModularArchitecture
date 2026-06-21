//
//  ContentView.swift
//  SampleModularArchitecture
//
//  Created by vickyir on 22/06/26.
//

import SwiftUI

// ── Features ──
import CockpitModule
import FlightMapModule

// ── Core ──
import CoreNavigation
import NetworkKit
import ECSKit

// MARK: - Content view
// The root view that handles navigation between features.
// Uses CoreNavigation.Router + NavigationStack to route
// between feature modules without them knowing about each other.

struct ContentView: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var telemetryBridge: TelemetryBridge
    @Environment(\.openImmersiveSpace) var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) var dismissImmersiveSpace

    var body: some View {
        NavigationStack(path: $router.path) {
            // ── Home screen ──
            VStack(spacing: 24) {
                Text("AeroSim")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Modular visionOS flight simulator")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Tap to enter cockpit (navigates to CockpitModule)
                Button("Enter cockpit") {
                    router.navigate(to: .cockpit(aircraftID: "a320-demo"))
                }
                .buttonStyle(.borderedProminent)

                // Open immersive 3D cockpit
                Button("Open 3D cockpit") {
                    Task {
                        await openImmersiveSpace(id: ImmersiveSpaceID.cockpit3D)
                    }
                }
                .buttonStyle(.bordered)
            }
            .padding()
            // ── Navigation destinations ──
            // This is where CoreNavigation.Destination maps to actual views.
            // The App layer resolves destinations to feature module views.
            .navigationDestination(for: Destination.self) { destination in
                switch destination {
                case .cockpit(let aircraftID):
                    // Create ViewModel with dependencies
                    let vm = CockpitViewModel(
                        weatherService: MockWeatherService(),
                        router: router,
                        telemetryBridge: telemetryBridge
                    )
                    CockpitView(
                        aircraftID: aircraftID,
                        viewModel: vm,
                        telemetryBridge: telemetryBridge
                    )

                case .flightMap(let flightPlanID):
                    FlightMapView(flightPlanID: flightPlanID)
                        .environmentObject(router)

                case .settings:
                    Text("Settings")
                }
            }
        }
    }
}


#Preview(windowStyle: .automatic) {
    ContentView()
}
