//
//  Loading.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct Loading: View {
    @State private var logoOpacity: Double = 0
    @State private var circleAngle: Double = 0
    var body: some View {
        ZStack {
            Background(backgroundNumber: 0)
            Image(.gameLogo)
                .resizable()
                .scaledToFit()
                .frame(height: screenHeight*0.3)
                .shadow(color: .black, radius: 5, x: 3, y: 7)
                .opacity(logoOpacity)
            Image(.loadingCircle)
                .resizable()
                .scaledToFit()
                .frame(height: screenHeight*0.1)
                .rotationEffect(Angle(degrees: circleAngle))
                .opacity(logoOpacity)
                .offset(y: screenHeight*0.35)
        }
        
        .onAppear {
            opacityAnimation()
            rotationAnimation()
        }
        
    }
    
    func opacityAnimation() {
        withAnimation(Animation.easeInOut(duration: 1)) {
            logoOpacity = 1
        }
    }
    
    func rotationAnimation() {
        withAnimation(Animation.easeInOut(duration: 1) .repeatForever(autoreverses: false)) {
            circleAngle = 360
        }
    }
    
}

#Preview {
    Loading()
}
