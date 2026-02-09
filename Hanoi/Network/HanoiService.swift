//
//  Untitled.swift
//  hanoi
//
//  Created by Alberto Ortiz on 08/02/26.
//

import Foundation
import Combine

protocol HanoiService {
    func fetchMoves(disks: Int) -> AnyPublisher<HanoiResponse, Error>
    func fetchNthMove(disks: Int, move: Int) -> AnyPublisher<HanoiNthResponse, Error>
}

class HanoiNetworkService: HanoiService {
    func fetchNthMove(disks: Int, move: Int) -> AnyPublisher<HanoiNthResponse, any Error> {
        guard let url = URL(string: "\(Configuration.baseURL)/api/\(Configuration.hanoiNthEndpoint)?code=\(Configuration.apiKey)") else {
            return Fail(error: Errors.ConfigurationError)
                    .eraseToAnyPublisher()
        }
        
        print(url)
        let requestBody: [String: Int] =
        ["numberOfDisks": disks,
         "n": move]
        
        return post(requestBody: requestBody, url: url)
        
    }
    
    func fetchMoves(disks: Int) -> AnyPublisher<HanoiResponse, Error> {
        guard let url = URL(string: "\(Configuration.baseURL)/api/\(Configuration.hanoiEndpoint)?code=\(Configuration.apiKey)") else {
            return Fail(error: Errors.ConfigurationError)
                    .eraseToAnyPublisher()
        }
        
        print(url)
        let requestBody: [String: Int] = ["disks": disks]
        
        return post(requestBody: requestBody, url: url)
    }
    
    func post<T: Codable>(requestBody: [String: Int], url: URL) -> AnyPublisher<T, Error> {
        print("post!!")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            return Fail(error: error)
                    .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map { (data: Data, response: URLResponse) -> Data in
                if let str = String(data: data, encoding: .utf8) {
                    print("Received data: \(str)")
                }
                return data
            }
            .tryMap { data -> T in
                do {
                    return try JSONDecoder().decode(T.self, from: data)
                } catch {
                    print("Decoding error: \(error)")
                    throw error
                }
            }
            .eraseToAnyPublisher()
    }
}
