//
//  BuildingsLayer.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 18.09.2025.
//

import SwiftUI

struct BuildingsLayer: View {
    @ObservedObject var gameField: GameField
    let cellSize: CGFloat
    let onBuildingTap: (Building) -> Void
    
    var body: some View {
        ZStack {
            // Отображаем здания из gameField.buildings
            ForEach(gameField.buildings) { building in
                ZStack {
                    // Основное здание
                    BuildingView(
                        building: building,
                        cellSize: cellSize
                    )
                    .onTapGesture {
                        if building.isFull {
                            onBuildingTap(building)
                        }
                    }
                    
                    // Белая тень для полных зданий
                    if building.isFull {
                        BuildingView(
                            building: building,
                            cellSize: cellSize
                        )
                        .shadow(color: .white, radius: 10, x: 0, y: 0)
                        .opacity(0.8)
                        .allowsHitTesting(false) // Только декоративная тень
                    }
                }
            }
            
            // Отображаем полоски прогресса над зданиями
            ForEach(gameField.buildings) { building in
                let centerX = CGFloat(building.column) * cellSize + cellSize * CGFloat(building.type.size) / 2
                let topY = CGFloat(building.row) * cellSize - cellSize * 0.4 // Немного выше здания
                
                BuildingProgressView(building: building, cellSize: cellSize)
                    .position(x: centerX, y: topY)
            }
        }
        .frame(
            width: cellSize * 7,  // Ширина игрового поля
            height: cellSize * 10 // Высота игрового поля
        )
    }
}

struct BuildingView: View {
    let building: Building
    let cellSize: CGFloat
    
    var body: some View {
        let houseSize = building.type.size
        
        Image(building.currentImage)
            .resizable()
            .scaledToFit()
            .frame(
                width: cellSize * CGFloat(houseSize),
                height: cellSize * CGFloat(houseSize)
            )
            .position(
                x: cellSize * CGFloat(building.column) + cellSize * CGFloat(houseSize) / 2,
                y: cellSize * CGFloat(building.row) + cellSize * CGFloat(houseSize) / 2
            )
    }
} 