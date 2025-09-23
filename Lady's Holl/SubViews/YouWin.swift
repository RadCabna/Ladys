//
//  YouWin.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 23.09.2025.
//

import SwiftUI

struct YouWin: View {
    @AppStorage("points") var points = 0
    @AppStorage("levelNumber") var levelNumber = 1
    @State private var levelsData = UserDefaults.standard.array(forKey: "levelsData") as? [Int] ?? [1,0,0,0,0,0,0,0,0]
    @State private var levelsDataArray = Arrays.levelsDataArray
    @State private var glitOpacity: Double = 0
    @State private var glitScale: Double = 1
    @Binding var result: Int
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            Image(.gliters)
                .resizable()
                .scaledToFit()
                .scaleEffect(x: glitScale, y: glitScale)
                .opacity(glitOpacity)
            VStack {
                Image(.youWin)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.55)
                Image(.starFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.04)
                    .overlay(
                        HStack(spacing: screenHeight*0.002) {
                            ForEach(1..<4, id: \.self) { index in
                                if levelsData[levelNumber-1] > index {
                                    Image(.yellowStar)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: index == 2 ? screenHeight*0.035 : screenHeight*0.028)
                                        .offset(y: index != 2 ? screenHeight*0.003 : 0)
                                } else {
                                    Image(.whiteStar)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: index == 2 ? screenHeight*0.035 : screenHeight*0.028)
                                        .offset(y: index != 2 ? screenHeight*0.003 : 0)
                                }
                            }
                        }
                    )
                Image("+100Frame")
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.07)
                MenuButton(name: "MENU")
                MenuButton(name: "NEXT LVL")
            }
        }
        
        .onAppear {
            glitAnimation()
            updateLevelsProgress()
        }
        
    }
    
    func updateLevelsProgress() {
        switch result {
        case levelsDataArray[levelNumber - 1].goal..<Int(Double(levelsDataArray[levelNumber - 1].goal) + Double(levelsDataArray[levelNumber - 1].goal)*0.2):
            if levelsData[levelNumber-1] < 2 {
                levelsData[levelNumber-1] = 2
            }
        case Int(Double(levelsDataArray[levelNumber - 1].goal) + Double(levelsDataArray[levelNumber - 1].goal)*0.2)..<Int(Double(levelsDataArray[levelNumber - 1].goal) + Double(levelsDataArray[levelNumber - 1].goal)*0.4):
            if levelsData[levelNumber-1] < 3 {
                levelsData[levelNumber-1] = 3
            }
        case Int(Double(levelsDataArray[levelNumber - 1].goal) + Double(levelsDataArray[levelNumber - 1].goal)*0.4)...:
            if levelsData[levelNumber-1] < 4 {
                levelsData[levelNumber-1] = 4
            }
        default:
            break
        }
        points += 100
        levelsData[levelNumber] = 1
        UserDefaults.standard.set(levelsData, forKey: "levelsData")
    }
    
    func glitAnimation() {
        withAnimation(Animation.easeInOut(duration: 2)) {
            glitOpacity = 1
        }
        withAnimation(Animation.easeInOut(duration: 5)) {
            glitScale = 1.2
        }
    }
    
}

#Preview {
    YouWin(result: .constant(500))
}
