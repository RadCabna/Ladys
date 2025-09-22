//
//  GameCellView.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 18.09.2025.
//

import SwiftUI

struct GameCellView: View {
    let cell: GameCell
    
    var body: some View {
        ZStack {
            Image(.empteyFrame)
                .resizable()
                .scaledToFit()
                .frame(height: screenHeight * 0.06)
            
            // Содержимое клетки
            switch cell.content {
            case .empty:
                EmptyView()
            case .road(let roadType, let isVertical):
                Image(roadType.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight * 0.06)
                    .rotationEffect(.degrees(isVertical ? 90 : 0))
            case .house(let houseType):
                Image(houseType.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight * 0.06)
            case .buildRect:
                Image(.boildRect)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight * 0.06)
            }
        }
    }
} 