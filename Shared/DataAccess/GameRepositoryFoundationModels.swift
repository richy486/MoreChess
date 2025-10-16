//
//  Untitled.swift
//  MoreChess
//
//  Created by Richard Adem on 16/10/2025.
//
import FoundationModels
/*
 [
 -1, -1, -1, -1, -1, -1,
 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0,
 0, 0, 0, 1, 0, 0,
 1, 1, 1, 0, 1, 1]


 */

class GameRepositoryFoundationModels: GameRepository {
  let session: LanguageModelSession

  init() {
    let instructions =
      """
      Suggest a chess move for a game made up of only pawns. The board is represented by a 1d array
      of a 6x6 board. Your player is represented by 2 and your opponent is 1. Empty spaces are
      0.
      """
    session = LanguageModelSession(instructions: instructions)
  }
  func fetchBoard(
    currentPlayer: Player,
    opponent: Player,
    currentBoard board: Board2<GamePiece?>,
    columnCount: Int,
    rowCount: Int
  ) async -> Board2<GamePiece?> {

    let beforeFloatBoard: [Int] = board.grid.map {
      if let player = $0?.player {
        return player.local ? 1 : 2
      }
      return 0
    }

    let prompt = "The board: \(beforeFloatBoard). Move one of your pieces represented by 2 and return the indexes."
    print("prompt: \(prompt)")
    let response: LanguageModelSession.Response<String>
    do {
      response = try await session.respond(to: prompt)
    } catch {
      print("Error: \(error)")
      return board
    }
    print("response: \(response.rawContent)")
    return board
  }
}
