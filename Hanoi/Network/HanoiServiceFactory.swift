//
//  Network.swift
//  hanoi
//
//  Created by Alberto Ortiz on 08/02/26.
//

enum AppEnvironment {
    case production
    case testing
}

enum HanoiServiceFactory {
    static func createUserService(for environment: AppEnvironment) -> HanoiService {
        switch environment {
        case .production:
            return HanoiNetworkService()
        default:
            return HanoiNetworkService()
        }
    }
}
