//
//  HouseSelector.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 18.09.2025.
//

import SwiftUI

struct HouseSelector: View {
    @Binding var gamePoints: Int
    @State private var selectGarage = Arrays.selectGarage
    @Binding var choseGaragwPresented: Bool
    let onHouseSelected: (HouseType) -> Void
    
    var body: some View {
        ZStack {
            HStack {
                HStack {
                    Image(.backButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                        .onTapGesture {
                            choseGaragwPresented.toggle()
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
                ForEach(0..<selectGarage.count, id: \.self) { item in
                    Image(.selectItemFrame)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.12)
                        .overlay(
                            ZStack {
                                HStack {
                                    Image(selectGarage[item].image)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: screenHeight*0.1)
                                    VStack (spacing: 0) {
                                        Text(selectGarage[item].name)
                                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.04))
                                            .foregroundStyle(Color(.text1))
                                        Text("\(selectGarage[item].cost) Points")
                                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.035))
                                            .foregroundStyle(Color(.text2))
                                    }
                                    .frame(width: screenHeight*0.13)
                                    Image(.buyButton)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: screenHeight*0.04)
                                }
                                if gamePoints < selectGarage[item].cost {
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
                            if gamePoints >= selectGarage[item].cost {
                                if let houseType = HouseType.allCases.first(where: { $0.rawValue == selectGarage[item].image }) {
                                    onHouseSelected(houseType)
                                }
                            }
                        }
                }
            }
        }
    }
}

#Preview {
    HouseSelector(gamePoints: .constant(1000), choseGaragwPresented: .constant(true), onHouseSelected: { _ in })
} 
