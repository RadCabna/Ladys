//
//  YouLose.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 23.09.2025.
//

import SwiftUI

struct YouLose: View {
    @Binding var youLose: Bool
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            VStack {
                Image(.youLose)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.55)
                Image("+0Frame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.07)
                MenuButton(name: "MENU")
                MenuButton(name: "RESTART")
                    .onTapGesture {
                        youLose.toggle()
                    }
            }
        }
    }
}

#Preview {
    YouLose(youLose: .constant(true))
}
