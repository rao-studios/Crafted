//  WHAT: Crafted's first run: welcome, the model downloaded (or found where Craft or Adverb put it), the person's role,
//        then Crafted opens. Locked until the model is on disk and a role is chosen.
//  IN:   ModelService (what is here, a download's progress), EnvironmentService (this Mac), PreferencesService (role).
//  OUT:  ModelService (download, cancel), PreferencesService (role), CraftedAppRoot (Done).
//  PIN:  Nothing downloads until the person clicks. A copy Craft or Adverb downloaded is found and the step is already
//        green.

import CraftedCore
import CraftedRuntime
import Granite
import SwiftUI

struct Onboarding: GraniteComponent {
    @Command var center: Center
    @Relay var models: ModelService
    @Relay var environment: EnvironmentService
    @Relay var preferences: PreferencesService

    /// Download progress shows as it moves; this Mac shows once it is read.
    @StateObject var clock = RelayClock([.on(ModelService.self), .on(EnvironmentService.self), .on(PreferencesService.self)])
}

extension Onboarding {
    /// The walk through the steps; what each step shows is a service's.
    struct Center: GraniteCenter {
        struct State: GraniteState {
            var step: OnboardingStep = .welcome
            /// Done could not open Crafted: what is still missing.
            var stillMissing: String?
        }

        @Store var state: State
    }
}
