//
//  Move.swift
//  hanoi
//
//  Created by Alberto Ortiz on 08/02/26.
//


public struct HanoiResponse: Codable {
    var disks: Int
    var movesCount: Int
    var moves: [HanoiMove]
    
    enum CodingKeys: String, CodingKey {
        case disks = "disks"
        case movesCount = "moves_count"
        case moves = "moves"
    }
}

public struct HanoiNthResponse: Codable {
    let disks, moveNumber, totalMoves: Int
    let move: HanoiMove
    let description: String
}


public struct HanoiMove: Codable {
    var fromRod: Int
    var toRod: Int
}
