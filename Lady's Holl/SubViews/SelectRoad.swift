//
//  SelectRoad.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct SelectRoad: View {
    @Binding var gamePoints: Int
    @State private var selectRoad = Arrays.selectRoad
    @Binding var choseRoadPresented: Bool
    let onRoadSelected: (RoadType) -> Void
    
    var body: some View {
        ZStack {
            HStack {
                HStack {
                    Image(.backButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                        .onTapGesture {
                            choseRoadPresented.toggle()
                        }
                    Image(.homeButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                    Spacer()
                    Image(.pointsFrame)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                        .overlay(
                            Text("POINTS: \(gamePoints)")
                                .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                                .foregroundStyle(Color(.text1))
                                .offset(y: screenHeight*0.003)
                            )
                }
                .padding(.horizontal)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            VStack {
                ForEach(0..<selectRoad.count, id: \.self) { item in
                    Image(.selectItemFrame)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.12)
                        .overlay(
                            ZStack {
                                HStack {
                                    Image(selectRoad[item].image)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: screenHeight*0.1)
                                        .frame(width: screenHeight*0.08)
                                    VStack (alignment: .leading, spacing: 0) {
                                        Text(selectRoad[item].name)
                                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.04))
                                            .foregroundStyle(Color(.text1))
                                        Text("\(selectRoad[item].cost) Points")
                                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.035))
                                            .foregroundStyle(Color(.text2))
                                            .offset(y: -screenHeight*0.005)
                                    }
                                    .frame(width: screenHeight*0.13)
                                    .offset(x: -screenHeight*0.01)
                                    Image(.buyButton)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: screenHeight*0.04)
                                }
                                Text(selectRoad[item].subText)
                                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.03))
                                    .foregroundStyle(Color(.text2))
                                    .offset(x: screenHeight*0.05, y: screenHeight*0.045)
                                if gamePoints < selectRoad[item].cost {
                                    ZStack {
                                        Rectangle()
                                            .mask(
                                                Image(.selectItemFrame)
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(height: screenHeight*0.12)
                                            )
                                            .opacity(0.4)
                                        Image(.lock)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: screenHeight*0.06)
                                    }
                                }
                            }
                        )
                        .onTapGesture {
                            if gamePoints >= selectRoad[item].cost {
                                let roadType = RoadType.allCases[item]
                                onRoadSelected(roadType)
                            }
                        }
                }
            }
        }
    }
}

#Preview {
    SelectRoad(gamePoints: .constant(1000), choseRoadPresented: .constant(true)) { _ in }
}
