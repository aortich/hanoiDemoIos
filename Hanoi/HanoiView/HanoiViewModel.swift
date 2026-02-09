//
//  HanoiViewModel.swift
//  hanoi
//
//  Created by Alberto Ortiz on 08/02/26.
//

import Foundation
import Combine

final class HanoiViewModel: ObservableObject {
    @Published var numberOfDisks: Int = 3
    @Published var moveNumber: Int = 0
    @Published private(set) var move: HanoiMove?
    @Published private(set) var isLoading = false
    @Published public var isAnimating = false
    @Published public var hasFinished = false
    @Published public var isPaused = false
    @Published private(set) var error: Error?
    private let hanoiService: HanoiService
    private var cancellables = Set<AnyCancellable>()
    
    init(hanoiService: HanoiService) {
        self.hanoiService = hanoiService
        
        $moveNumber
            .dropFirst()
            .sink { [weak self] newMoveNumber in
                self?.loadNthMove(numberOfDisks: self?.numberOfDisks ?? 0, move: newMoveNumber)
            }
            .store(in: &cancellables)
        
        $isPaused
            .dropFirst()
            .sink { [weak self] paused in
                if !paused {
                    guard let numberOfDisks = self?.numberOfDisks,
                          let moveNumber = self?.moveNumber else {
                        return
                    }
                    print(moveNumber)
                    //self?.loadNthMove(numberOfDisks: numberOfDisks, move: moveNumber)
                    
                }
                
            }
        
        $isAnimating
            .dropFirst()
            .sink { [weak self] animating in
                if animating {
                    guard let numberOfDisks = self?.numberOfDisks,
                          let moveNumber = self?.moveNumber else {
                        return
                    }
                    print(moveNumber)
                    //self?.loadNthMove(numberOfDisks: numberOfDisks, move: moveNumber)
                }
                
            }
            .store(in: &cancellables)
        
    }
    
    func loadNthMove(numberOfDisks: Int, move: Int) {
        if !isAnimating {
            return
        }
        
        if move == 0 {
            print("Animation hasn't started yet")
            return
        }
        guard numberOfDisks > 0 else {
            print("Invalid number of disks: \(numberOfDisks)")
            return
        }
        
        hanoiService.fetchNthMove(disks: numberOfDisks, move: move)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] result in
                    self?.move = result.move
                }
            )
            .store(in: &cancellables)
    }
    
    func animationComplete() {
        let limit = pow(2, numberOfDisks)
        let n = Decimal(moveNumber)
        if(n >= limit - 1) {
            self.isAnimating = false
            self.hasFinished = true
            return
        }
        
        //incrementNumber
        moveNumber += 1
    }
    
    func solutionComplete() {
        self.hasFinished = true
    }
    
    func resetAnimation() {
        self.hasFinished = false
        self.moveNumber = 0
        self.isAnimating = false
        self.isPaused = false
    }
}
