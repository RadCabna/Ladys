//
//  GameGrid.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 18.09.2025.
//

import SwiftUI

struct GameGrid: View {
    @ObservedObject var gameField: GameField
    @Binding var gamePoints: Int
    let onFirstAction: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<10, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { col in
                        GameCellView(cell: gameField.cells[row][col])
                            .onTapGesture {
                                handleCellTap(row: row, column: col)
                            }
                    }
                }
            }
        }
    }
    
    private func handleCellTap(row: Int, column: Int) {
        // Не обрабатываем нажатия на ячейки где есть здания
        for building in gameField.buildings {
            let size = building.type.size
            if row >= building.row && row < building.row + size &&
               column >= building.column && column < building.column + size {
                return // Пропускаем обработку если это ячейка здания
            }
        }
        
        // Если дорога завершена и нажали на клетку с дорогой - запускаем режим апгрейда
        if gameField.isRoadCompleted {
            let cell = gameField.cells[row][column]
            if case .road = cell.content, let roadType = cell.roadType, roadType != .asphalt {
                gameField.startRoadUpgrade(at: row, column: column)
                return
            }
        }
        
        if gameField.isBuildingRoad && gameField.canBuildRoads {
            if gameField.canAffordRoad(gamePoints) {
                let success = gameField.buildRoad(at: row, column: column, gamePoints: &gamePoints)
                if success {
                    onFirstAction() // Запускаем таймер при первом действии
                }
            }
        } else if gameField.isBuildingHouse {
            if gameField.canAffordHouse(gamePoints) {
                let success = gameField.buildHouse(at: row, column: column, gamePoints: &gamePoints)
                if success {
                    onFirstAction() // Запускаем таймер при первом действии
                }
            }
        }
    }
} 