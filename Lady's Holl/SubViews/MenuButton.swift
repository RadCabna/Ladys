//
//  MenuButton.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct MenuButton: View {
    var name = "PLAY"
    var body: some View {
        Image(.menuButtonFrame)
            .resizable()
            .scaledToFit()
            .frame(height: screenHeight*0.08)
            .overlay(
                Text(name)
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.06))
                    .foregroundStyle(Color(.text3))
                    .offset(y: screenHeight*0.004)
            )
    }
}

#Preview {
    MenuButton()
}
