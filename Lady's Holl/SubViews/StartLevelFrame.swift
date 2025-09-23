//
//  StartLevelFrame.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 23.09.2025.
//

import SwiftUI

struct StartLevelFrame: View {
    @AppStorage("levelNumber") var levelNumber = 1
    @State private var levelsDataArray = Arrays.levelsDataArray
    @State private var capital = 250
    @State private var goal = 500
    @State private var time = 300
    @Binding var isStartLevelFrameShown: Bool
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Image(.startLevelFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.2)
                VStack(spacing: 0) {
                    Text("LVL \(levelNumber)")
                        .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                        .foregroundStyle(Color(.text1))
                    Text("Initial capital: $\(capital)")
                        .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.045))
                        .foregroundStyle(Color(.text1))
                        .offset(y: -screenHeight*0.01)
                    Text("Time: \(secondsToTimeString(time)) min")
                        .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.03))
                        .foregroundStyle(Color(.text2))
                        .offset(y: -screenHeight*0.013)
                    MenuButton(name: "START", size: 0.7)
                        .offset(y: -screenHeight*0.01)
                        .onTapGesture {
                            isStartLevelFrameShown.toggle()
                        }
                    
                }
            }
            Text("GOAL")
                .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.08))
                .foregroundStyle(Color(.text1))
                .offset(y: screenHeight*0.003)
            Image(.goalFrame)
                .resizable()
                .scaledToFit()
                .frame(height: screenHeight*0.07)
                .overlay(
                    Text("POINTS: \(goal)")
                        .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                        .foregroundStyle(Color(.text1))
                        .offset(y: screenHeight*0.003)
                )
        }
        
        .onAppear {
            updateLevelsData()
        }
        
    }
    
    func updateLevelsData() {
        capital = levelsDataArray[levelNumber - 1].capital
        goal = levelsDataArray[levelNumber - 1].goal
        time = levelsDataArray[levelNumber - 1].time
    }
    
    func secondsToTimeString(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
}

#Preview {
    StartLevelFrame(isStartLevelFrameShown: .constant(true))
}
