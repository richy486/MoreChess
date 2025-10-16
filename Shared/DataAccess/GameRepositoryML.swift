//
//  GameRepositoryML.swift
//  MoreChess
//
//  Created by Richard Adem on 24/02/2025.
//

import CoreML

extension DQN_PawnGameOutput {
  var q_values: MLMultiArray {
    return var_16
  }
}


class GameRepositoryML: GameRepository {
  private let model: DQN_PawnGame  // Name must match your .mlmodel file
  private let moves: [(Int, Int, Int, Int)]
  init?() {
    guard let mlModel = try? DQN_PawnGame(configuration: MLModelConfiguration()) else {
      return nil
    }
    self.model = mlModel
    moves = Self.generateMoves(boardSize: 6) // TODO: don't hard code this
  }

  func fetchBoard(currentPlayer: Player,
                  opponent: Player,
                  currentBoard board: Board2<GamePiece?>,
                  columnCount: Int,
                  rowCount: Int) async -> Board2<GamePiece?> {


    let beforeFloatBoard: [Float] = board.grid.map {
      if let player = $0?.player {
        return player.local ? 1 : -1
      }
      return 0
    }.reversed()

    print("Swift Model Input:", beforeFloatBoard)

    let startingBoard: [Float] = [1,1,1,1,1,1,
     0,0,0,0,0,0,
     0,0,0,0,0,0,
     0,0,0,0,0,0,
     0,0,0,0,0,0,
    -1,-1,-1,-1,-1,-1]



//    var updatedBoard = board
//
//    guard let bestMove = getBestMove(boardState: mlBoard) else {
//      print("no best move")
//      return board
//    }
//
//    guard let piece = updatedBoard[bestMove.from.column, bestMove.from.row] else {
//      print("no piece at \(bestMove.from)")
//      return board
//    }
//
//    print("from: \(bestMove.from), to: \(bestMove.to)")
//
//    updatedBoard[bestMove.from.column, bestMove.from.row] = nil
//    updatedBoard[bestMove.to.column, bestMove.to.row] = piece

    guard let afterFloatBoard = getBestMoveInBoardState(boardState: beforeFloatBoard) else {
      print("no best move")
      return board
    }

//    var removes: [Int] = []
//    var adds: [Int] = []
//    for i in 0..<beforeFloatBoard.count {
//      let beforePiece = beforeFloatBoard[i]
//      let afterPiece = afterFloatBoard[i]
//
//      if beforePiece != afterPiece {
//        if beforePiece == 0 {
//          removes.append(i)
//        }
//      }
//
//    }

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




//    let updatedBoard = floatBoard.map { $0 == 1 ? GamePiece(pieceBase: .pawn, player: player.local

//    return updatedBoard
//    fatalError()
    return board
  }





  func getBestMove(boardState: [Float]) -> (from: GridCoordinate, to:GridCoordinate)? {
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

    // Extract the best move index
//    let moveIndex = output.output.argmax()  // Assuming output is an array of action values

//    let moves = [
//      (0, 0, 1, 0), (0, 1, 1, 1), (0, 2, 1, 2), (0, 3, 1, 3),
//      (1, 0, 2, 0), (1, 1, 2, 1), (1, 2, 2, 2), (1, 3, 2, 3),
//      (2, 0, 3, 0), (2, 1, 3, 1), (2, 2, 3, 2), (2, 3, 3, 3),
//      (3, 0, 2, 0), (3, 1, 2, 1), (3, 2, 2, 2), (3, 3, 2, 3)
//    ]

    let moveIndex = output.q_values.argmax()
    print("Raw Model Output: \(output.q_values)")


    print("move index: \(moveIndex)/ \(moves.count)")

    if boardState[moveIndex] != -1 {
        print("Invalid move selection: AI is picking a human piece!")
        return nil
    }

    print("Available Moves:", moves)



    let move = moves[moveIndex]
    return (from: .init(column: move.0, row: move.1), to: .init(column: move.2, row: move.3))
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

  static func generateMoves(boardSize: Int) -> [(Int, Int, Int, Int)] {
      var moves: [(Int, Int, Int, Int)] = []

      for x in 0..<boardSize {
          for y in 0..<boardSize {
              // Forward move (pawn moves one step forward)
              if x + 1 < boardSize {
                  moves.append((x, y, x + 1, y))
              }

              // Diagonal left attack
              if x + 1 < boardSize && y - 1 >= 0 {
                  moves.append((x, y, x + 1, y - 1))
              }

              // Diagonal right attack
              if x + 1 < boardSize && y + 1 < boardSize {
                  moves.append((x, y, x + 1, y + 1))
              }
          }
      }

      return moves
  }
}

// Helper to get argmax from MLMultiArray
extension MLMultiArray {
    func argmax() -> Int {
        var maxIndex = 0
        var maxValue = self[0].floatValue
        for i in 1..<self.count {
            if self[i].floatValue > maxValue {
                maxValue = self[i].floatValue
                maxIndex = i
            }
        }
        return maxIndex
    }
}
