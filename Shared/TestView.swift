//
//  TestView.swift
//  MoreChess (iOS)
//
//  Created by Richard Adem on 18/03/2025.
//

import SwiftUI
import CoreML

struct TestView: View {
  private let model: DQN_PawnGame  // Name must match your .mlmodel file

  init() {
    let mlModel = try! DQN_PawnGame(configuration: MLModelConfiguration())
    self.model = mlModel
  }

  var body: some View {
    Text("Hello, World!")
      .onAppear {

        // AI is player 1

        print("-------------")
        let beforeFloatBoard: [Float] =
        [1,1,1,1,1,1,
         0,0,0,0,0,0,
         0,0,0,0,0,0,
         0,0,0,0,0,0,
         0,0,0,0,0,0,
        -1,-1,-1,-1,-1,-1]




        guard let afterFloatBoard = getBestMoveInBoardState(boardState: beforeFloatBoard) else {
          print("no best move")
          return
        }

        // map to int
        print("Before:")
        let bi = beforeFloatBoard.map(Int.init)
        print("\(bi[0]) \(bi[1]) \(bi[2]) \(bi[3]) \(bi[4]) \(bi[5])")
        print("\(bi[6]) \(bi[7]) \(bi[8]) \(bi[9]) \(bi[10]) \(bi[11])")
        print("\(bi[12]) \(bi[13]) \(bi[14]) \(bi[15]) \(bi[16]) \(bi[17])")
        print("\(bi[18]) \(bi[19]) \(bi[20]) \(bi[21]) \(bi[22]) \(bi[23])")
        print("\(bi[24]) \(bi[25]) \(bi[26]) \(bi[27]) \(bi[28]) \(bi[29])")
        print("\(bi[30]) \(bi[31]) \(bi[32]) \(bi[33]) \(bi[34]) \(bi[35])")

        print("After:")
        let ai = afterFloatBoard.map(Int.init)
        print("\(ai[0]) \(ai[1]) \(ai[2]) \(ai[3]) \(ai[4]) \(ai[5])")
        print("\(ai[6]) \(ai[7]) \(ai[8]) \(ai[9]) \(ai[10]) \(ai[11])")
        print("\(ai[12]) \(ai[13]) \(ai[14]) \(ai[15]) \(ai[16]) \(ai[17])")
        print("\(ai[18]) \(ai[19]) \(ai[20]) \(ai[21]) \(ai[22]) \(ai[23])")
        print("\(ai[24]) \(ai[25]) \(ai[26]) \(ai[27]) \(ai[28]) \(ai[29])")
        print("\(ai[30]) \(ai[31]) \(ai[32]) \(ai[33]) \(ai[34]) \(ai[35])")

      }
  }
  func getBestMoveInBoardState(boardState: [Float]) -> [Float]? {
    let boardSize = NSNumber(value: boardState.count)

    // Convert board state to MLMultiArray
    guard let inputArray = try? MLMultiArray(shape: [1, boardSize], dataType: .float32) else {
      print("no input array")
      return nil
    }

    for (index, value) in boardState.enumerated() {
      inputArray[index] = NSNumber(value: value)
    }

    // Make a prediction
    let input = DQN_PawnGameInput(board: inputArray)
    guard let output = try? model.prediction(input: input) else {
      print("no output")
      return nil
    }

    print("Raw output values:", output.var_19)

    let multiArray: MLMultiArray = output.q_values

    guard multiArray.dataType == .float32 else {
      fatalError("MLMultiArray is not of type Float32")
    }

    let count = multiArray.count

    guard count == boardState.count else {
      fatalError("MLMultiArray is size \(count), not the same as the input board \(boardState.count)")
    }

    let floatPointer = multiArray.dataPointer.bindMemory(to: Float.self, capacity: count)
    return Array(UnsafeBufferPointer(start: floatPointer, count: count))
  }
}

#Preview {
  TestView()
}
