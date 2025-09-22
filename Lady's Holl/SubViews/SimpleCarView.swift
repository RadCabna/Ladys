//
//  SimpleCarView.swift
//  Lady's Holl
//
//  Created by AI Assistant on 22.09.2025.
//

import SwiftUI

struct SimpleCarView: View {
    @ObservedObject var carManager: SimpleCarManager
    
    var body: some View {
        ZStack {
            ForEach(carManager.cars) { car in
                Image("car_1")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 50) // Увеличил размер
                    .scaleEffect(x: car.xScale, y: car.yScale) // Добавил анимацию масштаба
                    .rotationEffect(.degrees(car.rotation))
                    .opacity(car.opacity)
                    .offset(x: car.xOffset, y: car.yOffset)
            }
        }
        .onTapGesture {
            carManager.addTestCar()
        }
    }
} 