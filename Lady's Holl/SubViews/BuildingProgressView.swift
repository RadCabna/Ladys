//
//  BuildingProgressView.swift
//  Lady's Holl
//
//  Created by AI Assistant on 22.09.2025.
//

import SwiftUI

struct BuildingProgressView: View {
    let building: Building
    let cellSize: CGFloat
    
    var body: some View {
        VStack(spacing: 0) {
            Text("\(building.currentCapacity)/\(building.maxCapacity)")
                .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.03))
                .foregroundStyle(Color(.text2))
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .cornerRadius(4)
            ZStack(alignment: .leading) {
                // Фон полоски
                Image(.houseLineBack)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.01)
                // Заполненная часть
                Image(.houseLineFront)
                    .resizable()
//                    .scaledToFit()
                    .frame(width: cellSize * CGFloat(building.type.size) * 0.8 * building.fillPercentage, height: screenHeight*0.01)
                    .cornerRadius(3)
            }
            
          
        }
    }
}

#Preview {
    let testBuilding = Building(type: .garage, row: 0, column: 0)
    BuildingProgressView(building: testBuilding, cellSize: 40)
} 
