//
//  UpgradeGarage.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 22.09.2025.
//

import SwiftUI

struct UpgradeGarage: View {
    let building: Building
    @Binding var gamePoints: Int
    let onClose: () -> Void
    let onUpgrade: (Building) -> Void
    let onReset: (Building, Int) -> Void
    
    @State private var currentBuilding: Building
    
    init(building: Building, gamePoints: Binding<Int>, onClose: @escaping () -> Void, onUpgrade: @escaping (Building) -> Void, onReset: @escaping (Building, Int) -> Void) {
        self.building = building
        self._gamePoints = gamePoints
        self.onClose = onClose
        self.onUpgrade = onUpgrade
        self.onReset = onReset
        self._currentBuilding = State(initialValue: building)
    }
    
    var body: some View {
        ZStack {
            Image(.upgradeFrame)
                .resizable()
                .scaledToFit()
                .frame(height: screenHeight*0.35)
                
            HStack {
                // Кнопка назад
                Button(action: {
                    onClose()
                }) {
                    Image(.backButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.07)
                }
                
                Spacer()
                    .frame(width: screenHeight*0.23)
                
                // Кнопка апгрейда
                Button(action: {
                    upgradeBuilding()
                }) {
                    Image(.levelUpButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.09)
                        .offset(y: screenHeight*0.01)
                }
                .disabled(gamePoints < 50 || currentBuilding.level >= 3)
                .opacity(gamePoints < 50 || currentBuilding.level >= 3 ? 0.4 : 1.0)
            }
            .offset(y: -screenHeight*0.15)
            
            VStack(spacing: 0) {
                Text("\(currentBuilding.type.name.uppercased()) (LVL \(currentBuilding.level))")
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                    .foregroundStyle(Color(.text1))
                
                Image(currentBuilding.currentImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.15)
                
                // Полоска заполненности
                BuildingProgressView(building: currentBuilding, cellSize: screenHeight * 0.06)
                    .padding(.vertical, 10)
                
                // Кнопка Reset
                Button(action: {
                    resetBuilding()
                }) {
                    ZStack {
                        Image(.menuButtonFrame)
                            .resizable()
                            .scaledToFit()
                            .frame(height: screenHeight*0.06)
                        
                        Text("Reset (+\(currentBuilding.currentCapacity * 2) points)")
                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.032))
                            .foregroundStyle(Color(.text3))
                    }
                }
                .disabled(currentBuilding.currentCapacity == 0)
                .opacity(currentBuilding.currentCapacity == 0 ? 0.4 : 1.0)
            }
        }
    }
    
    private func upgradeBuilding() {
        guard gamePoints >= 50, currentBuilding.level < 3 else { return }
        
        gamePoints -= 50
        currentBuilding.level += 1
        onUpgrade(currentBuilding)
    }
    
    private func resetBuilding() {
        guard currentBuilding.currentCapacity > 0 else { return }
        
        let pointsEarned = currentBuilding.currentCapacity * 2
        let resetBuilding = currentBuilding
        currentBuilding.currentCapacity = 0
        onReset(resetBuilding, pointsEarned)
    }
}

#Preview {
    UpgradeGarage(
        building: Building(type: .garage, row: 0, column: 0, currentCapacity: 25, level: 1),
        gamePoints: .constant(1000),
        onClose: {},
        onUpgrade: { _ in },
        onReset: { _, _ in }
    )
}
