//
//  Menu.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct Menu: View {
    @AppStorage("points") var points = 0
    @State private var offsetArray: [Double] = [1,1,1,1,1]
    @State private var logoOpacity: Double = 0
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            VStack(spacing: screenHeight*0.02) {
                Image(.gameLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.2)
                    .shadow(color: .black.opacity(0.5), radius: 5, x: 3, y: 7)
                    .opacity(logoOpacity)
                Image(.pointsFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.06)
                    .overlay(
                        Text("POINTS: \(points)")
                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                            .foregroundStyle(Color(.text1))
                            .offset(y: screenHeight*0.003)
                        )
                    .offset(y: screenHeight*offsetArray[0])
                MenuButton(name: "PLAY")
                    .offset(y: screenHeight*offsetArray[1])
                MenuButton(name: "SHOP")
                    .offset(y: screenHeight*offsetArray[2])
                MenuButton(name: "ACHIEVEMENTS")
                    .offset(y: screenHeight*offsetArray[3])
                MenuButton(name: "SETTINGS")
                    .offset(y: screenHeight*offsetArray[4])
            }
        }
        
        .onAppear {
            logoAnimation()
        }
        
    }
    
    func logoAnimation() {
        withAnimation(Animation.easeInOut(duration: 1)) {
            logoOpacity = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
           menuAnimation()
        }
    }
    
    func menuAnimation() {
        var delay: Double = 0
        for i in 0..<offsetArray.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(Animation.easeInOut(duration: 1)) {
                    offsetArray[i] = 0
                }
            }
            delay += 0.1
        }
       
    }
    
}

#Preview {
    Menu()
}
