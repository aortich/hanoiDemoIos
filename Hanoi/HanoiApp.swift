//
//  hanoiApp.swift
//  hanoi
//
//  Created by Alberto Ortiz on 02/02/26.
//

import SwiftUI

@main
struct HanoiApp: App {
    let hanoiService: HanoiService
    init() {
        self.hanoiService = HanoiServiceFactory.createUserService(for: .production)
    }
    var body: some Scene {
        WindowGroup {
            HanoiView(viewModel: HanoiViewModel(hanoiService: self.hanoiService))
        }
    }
}
