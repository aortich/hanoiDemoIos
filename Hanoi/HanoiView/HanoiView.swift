//
//  ContentView.swift
//  hanoi
//
//  Created by Alberto Ortiz on 02/02/26.
//

import SwiftUI

struct HanoiView: View {
    @StateObject private var viewModel: HanoiViewModel
    @State private var sceneManager: HanoiSceneManager?
    @State private var customMoves: [Move] = []
    
    init(viewModel: HanoiViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                // Controls panel
                VStack(alignment: .leading) {
                    HStack {
                        Text("Disks:")
                        Stepper("\(viewModel.numberOfDisks)", value: $viewModel.numberOfDisks , in: 3...50)
                            .onChange(of: viewModel.numberOfDisks) { oldValue, newValue in
                                print("number of disks changed from \(oldValue) to \(newValue)")
                                setupScene()
                            }
                    }
                    .padding(18)
                    HStack {
                        Spacer()
                
                        Button("Play") {
                            startAnimation(moves: [])
                        }
                        .disabled(viewModel.isAnimating)
                        Spacer()
                        if(viewModel.isAnimating) {
                            Button("Stop") {
                                stopAnimation()
                            }
                            Spacer()
                        } else if(viewModel.hasFinished || viewModel.isPaused) {
                            Button("Reset") {
                                viewModel.resetAnimation()
                                setupScene()
                            }
                            Spacer()
                        }
                    }
                    .onReceive(viewModel.$move) { newMove in
                        guard let currentMove = newMove else { return }
                        
                        sceneManager?.animateMove(currentMove) {
                            viewModel.animationComplete()
                        }
                    }
                }
                
                
                
                // SceneKit view
                if let sceneManager = sceneManager {
                    HanoiSceneView(scene: sceneManager.scene)
                        .edgesIgnoringSafeArea(.all)
                } else {
                    Text("Initializing...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Towers of Hanoi")
        }
        .onAppear {
            #if os(iOS)
            //requestOrientation(.landscape)
            #endif
            setupScene()
        }
    }
    
    private func setupScene() {
        sceneManager = HanoiSceneManager(numberOfDisks: viewModel.numberOfDisks)
    }
    
    private func requestOrientation(_ orientation: UIInterfaceOrientationMask) {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: orientation))
        }
    }
    

    
    private func startAnimation(moves: [Move]) {
        viewModel.isPaused = false
        viewModel.isAnimating = true
        if(moves.isEmpty) {
            startMoveCycle()
            return
        }
        
        guard let manager = sceneManager else { return }
       
        
        manager.animateMoves(moves, delayBetweenMoves: 0.5, moveDuration: 1.0) {
            DispatchQueue.main.async {
                viewModel.isAnimating = false
            }
        }
    }
    
    private func startMoveCycle() {
        if viewModel.moveNumber > 0 {
            viewModel.loadNthMove(numberOfDisks: viewModel.numberOfDisks, move: viewModel.moveNumber)
        } else {
            viewModel.moveNumber = 1
        }
    }
    
    private func stopAnimation() {
        // In a real implementation we would stop ongoing animations
        viewModel.isPaused = true
        viewModel.isAnimating = false
    }
    
    private func parseMoves(from text: String) -> [Move] {
        var moves: [Move] = []
        let lines = text.components(separatedBy: CharacterSet.newlines)
        for line in lines {
            let components = line.components(separatedBy: CharacterSet.whitespaces)
                .filter { !$0.isEmpty }
            guard components.count >= 2 else { continue }
            if let from = Int(components[0]), let to = Int(components[1]),
               from >= 0 && from <= 2 && to >= 0 && to <= 2 {
                moves.append(Move(from: from, to: to))
            }
        }
        return moves
    }
    
    private func formatMoves(_ moves: [Move]) -> String {
        moves.map { "\($0.from) \($0.to)" }.joined(separator: "\n")
    }
}

#Preview {
    //ContentView()
}
