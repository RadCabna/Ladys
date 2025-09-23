//
//  MenuButton.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct MenuButton: View {
    var name = "PLAY"
    var size: CGFloat = 1
    var body: some View {
        Image(.menuButtonFrame)
            .resizable()
            .scaledToFit()
            .frame(height: screenHeight*0.08*size)
            .overlay(
                Text(name)
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.068*size))
                    .foregroundStyle(Color(.text3))
                    .offset(y: screenHeight*0.004*size)
            )
    }
}

#Preview {
    MenuButton()
}
