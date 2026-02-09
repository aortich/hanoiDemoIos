//
//  Configuration.swift
//  hanoi
//
//  Created by Alberto Ortiz on 08/02/26.
//

import Foundation

enum Configuration {
    static var baseURL: String {
        /*guard let url = Bundle.main.infoDictionary?["API_BASE_URL"] as? String else {
         fatalError()
         }*/
        
        return API_BASE_URL
    }
    
    static var hanoiEndpoint: String {
        /*guard let key = Bundle.main.infoDictionary?["HANOI_ENDPOINT"] as? String else {
            fatalError()
        }*/
        
        return HANOI_ENDPOINT
    }
    
    static var hanoiNthEndpoint: String {
//        guard let key = Bundle.main.infoDictionary?["HANOINTH_ENDPOINT"] as? String else {
//            fatalError()
//        }
        
        return HANOINTH_ENDPOINT
    }
    
    static var apiKey: String {
//        guard let key = Bundle.main.infoDictionary?["API_KEY"] as? String else {
//            fatalError()
//        }
        
        return API_KEY
    }
}
