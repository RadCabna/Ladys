//
//  Shop.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 23.09.2025.
//

import SwiftUI

struct Shop: View {
    @AppStorage("points") var points = 0
    @State private var bgData = UserDefaults.standard.array(forKey: "bgData") as? [Int] ?? [2,0,0,0]
    @State private var carData = UserDefaults.standard.array(forKey: "carData") as? [Int] ?? [2,0,0,0]
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            HStack(alignment: .center) {
                Image(.homeButton)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.06)
               
                Spacer()
                Text("SHOP")
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.08))
                    .foregroundStyle(Color(.text1))
                    .offset(y: screenHeight*0.006)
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
            }
            .padding(.horizontal)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}

#Preview {
    Shop()
}
