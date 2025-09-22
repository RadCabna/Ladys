//
//  SelectLevel.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 18.09.2025.
//

import SwiftUI

struct SelectLevel: View {
    @State private var levelsData = UserDefaults.standard.array(forKey: "levelsData") as? [Int] ?? [1,0,0,0,0,0,0,0,0]
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            VStack {
                Text("SELECT LEVEL")
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.08))
                    .foregroundStyle(Color(.text1))
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: screenHeight*0.04) {
                    ForEach(0..<levelsData.count, id: \.self) { item in
                        if levelsData[item] >= 1 {
                            ZStack {
                                Image(.openLevel)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: screenHeight*0.12)
                                Text("\(item + 1)")
                                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.1))
                                    .foregroundStyle(Color(.text3))
                                    .offset(y: screenHeight*0.007)
                               if levelsData[item] >= 1 {
                                    Image(.starFrame)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: screenHeight*0.04)
                                        .overlay(
                                            HStack(spacing: screenHeight*0.002) {
                                                ForEach(1..<4, id: \.self) { index in
                                                    if levelsData[item] > index {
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
                                        .offset(y: screenHeight*0.05)
                                }
                            }
                        } else {
                            Image(.closeLevel)
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight*0.12)
                        }
                    }
                }
                .frame(width: screenHeight*0.4)
                Spacer()
                MenuButton(name: "MENU")
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    SelectLevel()
}
