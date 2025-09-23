//
//  Game.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import SwiftUI

struct Game: View {
    @AppStorage("bgNumber") var bgNumber = 1
    @AppStorage("levelNumber") var levelNumber = 1
    @State private var levelsDataArray = Arrays.levelsDataArray
    @State private var gamePoints = 250
    @State private var elapsedTime = 300
    @State private var goal = 500
    @State private var blackOpacity: Double = 0
    @State private var gameTimer: Timer?
    @State private var gameStarted = false
    @State private var selectHouse = false
    @State private var selectRoad = false
    @State private var showUpgradeGarage = false
    @State private var selectedBuilding: Building? = nil
    @State private var cargoLosses: [CargoLossEffect] = []
    @State private var isStartLevelFrameShown = false
    @State private var youLose = false
    @State private var youWin = false
    @StateObject private var gameField = GameField()
    @StateObject private var carManager = SimpleCarManager()
    
    var body: some View {
        ZStack {
            Background(backgroundNumber: bgNumber)
            
            // Игровое поле и машинки
            ZStack {
                // Фон для отмены режима апгрейда
                if gameField.isUpgradingRoad {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            gameField.cancelRoadUpgrade()
                        }
                        .zIndex(50)
                }
                
                // Игровое поле
                GameGrid(
                    gameField: gameField, 
                    gamePoints: $gamePoints,
                    onFirstAction: {
                        startGameTimer()
                    }
                )
                
                // Простой слой машинок
                SimpleCarView(carManager: carManager)
            }
            
            // Эффекты штрафа за потерянный груз
            ForEach(cargoLosses) { effect in
                let cellSize = screenWidth * 0.85 / 7  // Размер клетки
                let gridOriginX = screenWidth * 0.075 // Левый отступ сетки
                let gridOriginY = screenHeight * 0.2  // Верхний отступ сетки
                
                let xPos = gridOriginX + (CGFloat(effect.column) + 0.5) * cellSize
                let yPos = gridOriginY + (CGFloat(effect.row) + 0.5) * cellSize - 40 // -40 чтобы над машинкой
                
                Text("-\(effect.penalty)")
                    .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.05))
                    .foregroundColor(.red)
                    .opacity(effect.opacity)
                    .position(x: xPos, y: yPos)
                    .animation(.easeOut(duration: 0.5), value: effect.opacity)
            }
            
            // Слой зданий поверх всего (для обработки нажатий)
            BuildingsLayer(
                gameField: gameField,
                cellSize: screenHeight * 0.06,
                onBuildingTap: { building in
                    selectedBuilding = building
                    showUpgradeView()
                }
            )
            
            // Кнопка апгрейда дороги
            if gameField.isUpgradingRoad, let upgradePos = gameField.upgradeRoadPosition {
                let cellSize = screenWidth * 0.85 / 7
                let gridOriginX = screenWidth * 0.075
                let gridOriginY = screenHeight * 0.2
                
                let xPos = gridOriginX + (CGFloat(upgradePos.column) + 1.2) * cellSize // Справа от клетки
                let yPos = gridOriginY + (CGFloat(upgradePos.row) + 0.5) * cellSize
                
                Image("upgrade20")
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight * 0.05)
                    .position(x: xPos, y: yPos)
                    .onTapGesture {
                        if gameField.upgradeRoad(at: upgradePos.row, column: upgradePos.column, gamePoints: &gamePoints) {
                            print("🚧 Дорога улучшена!")
                        }
                    }
                    .zIndex(100) // Поверх всего
            }
            
            VStack {
                HStack {
                    Image(.homeButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                    Image(.restartButton)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.06)
                        .onTapGesture {
                            restartGame()
                        }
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
                Image(.timerFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: screenHeight*0.06)
                    .overlay(
                        Text("\(secondsToTimeString(elapsedTime))")
                            .font(Font.custom("Jomhuria-Regular", size: screenHeight*0.06))
                            .foregroundStyle(Color(.text2))
                            .offset(y: screenHeight*0.003)
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading)
                Spacer()
                HStack {
                    // Кнопка домов с миганием
                    Image(.addItemFrame)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.1)
                        .overlay(
                            Image("house1_1")
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenHeight*0.08)
                        )
                        .opacity(gameField.isBuildingHouse ? 0.6 : 1.0)
                        .scaleEffect(gameField.isBuildingHouse ? 0.95 : 1.0)
                        .animation(
                            gameField.isBuildingHouse ? 
                            Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true) : 
                            .default, 
                            value: gameField.isBuildingHouse
                        )
                        .onTapGesture {
                            if gameField.isBuildingHouse {
                                gameField.stopBuilding()
                            } else {
                                selectHouse.toggle()
                            }
                        }
                    
                    // Кнопка дорог с миганием (активна только после размещения здания)
                    Image(.addItemFrame)
                        .resizable()
                        .scaledToFit()
                        .frame(height: screenHeight*0.1)
                        .overlay(
                            HStack {
                                Image(.selectRoad3)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: screenHeight*0.08)
                                Image(.plus)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: screenHeight*0.03)
                            }
                        )
                        .opacity(gameField.isRoadCompleted ? 0.4 : (gameField.isBuildingRoad ? 0.6 : (gameField.canBuildRoads ? 1.0 : 0.4)))
                        .scaleEffect(gameField.isBuildingRoad ? 0.95 : 1.0)
                        .animation(
                            gameField.isBuildingRoad ? 
                            Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true) : 
                            .default, 
                            value: gameField.isBuildingRoad
                        )
                        .onTapGesture {
                            if gameField.canBuildRoads && !gameField.isRoadCompleted {
                                if gameField.isBuildingRoad {
                                    gameField.stopBuilding()
                                } else {
                                    selectRoad.toggle()
                                }
                            }
                        }
                    
                    Spacer()
                }
                .padding(.leading, screenHeight*0.02)
            }
            
            Color.black.ignoresSafeArea().opacity(blackOpacity)
            
            if selectRoad {
                SelectRoad(
                    gamePoints: $gamePoints,
                    choseRoadPresented: $selectRoad,
                    onRoadSelected: { roadType in
                        gameField.selectRoad(roadType)
                        selectRoad = false
                    }
                )
            }
            if selectHouse {
                HouseSelector(
                    gamePoints: $gamePoints,
                    choseGaragwPresented: $selectHouse,
                    onHouseSelected: { houseType in
                        gameField.selectHouse(houseType)
                        selectHouse = false
                    }
                )
            }
            
            if youLose {
                YouLose(youLose: $youLose)
            }
            
            if youWin {
                YouWin(result: $gamePoints)
            }
            
            if isStartLevelFrameShown {
                ZStack {
                    Color.black.opacity(blackOpacity).ignoresSafeArea()
                    StartLevelFrame(isStartLevelFrameShown: $isStartLevelFrameShown)
                }
            }
            
            if showUpgradeGarage {
                Color.black.opacity(blackOpacity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        hideUpgradeView()
                    }
            }
            
            // UpgradeGarage поверх затемнения
            if showUpgradeGarage, let building = selectedBuilding {
                UpgradeGarage(
                    building: building,
                    gamePoints: $gamePoints,
                    onClose: {
                        hideUpgradeView()
                    },
                    onUpgrade: { updatedBuilding in
                        gameField.upgradeBuilding(updatedBuilding)
                    },
                    onReset: { resetBuilding, pointsEarned in
                        gameField.resetBuilding(resetBuilding)
                        gamePoints += pointsEarned
                    }
                )
                .scaleEffect(showUpgradeGarage ? 1.0 : 0.8)
                .opacity(showUpgradeGarage ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.3), value: showUpgradeGarage)
            }
        }
        
        .onChange(of: youLose) { _ in
            if !youLose {
                restartGame()
            }
        }
        
        .onChange(of: selectRoad) { _ in
            if selectRoad {
                showSubView()
            } else {
                hideSubView()
            }
        }
        
        .onChange(of: isStartLevelFrameShown) { _ in
            if isStartLevelFrameShown {
                showSubView()
            } else {
                hideSubView()
            }
        }
        
        .onChange(of: selectHouse) { _ in
            if selectHouse {
                showSubView()
            } else {
                hideSubView()
            }
        }
        
        .onChange(of: elapsedTime) { _ in
            if elapsedTime <= 0 {
                if gamePoints >= goal {
                    youWin = true
                } else {
                    youLose = true
                }
            }
        }
        
                 .onAppear {
             // Устанавливаем вертикальную ориентацию для игры
             OrientationManager.shared.isHorizontalLock = true
             
             isStartLevelFrameShown = true
             updateLevelsData()
                 // Связываем carManager с gameField
                 carManager.gameField = gameField
                
                // Подключаем создание умной машинки при постройке дороги
                gameField.onRoadBuilt = {
                    print("🚧 Дорога построена - создаем умную машинку!")
                    carManager.addCarOnRoad()
                }
                
                // Подключаем обновление интервала спавна при изменении уровня зданий
                gameField.onBuildingLevelChanged = {
                    print("🏗️ Уровень здания изменился - обновляем интервал спавна!")
                    carManager.updateSpawnInterval()
                }
                
                // Подключаем обработку потери груза
                carManager.onCargoLoss = { penalty, row, column in
                    if !youWin && !youLose {
                        gamePoints -= penalty
                        showCargoLossEffect(penalty: penalty, row: row, column: column)
                    }
                }
                
                // Подключаем проверку активности игры
                carManager.isGameActive = {
                    return elapsedTime > 0 && gameStarted
                }
                          }
              .onDisappear {
                  stopGameTimer()
                  // Сбрасываем блокировку ориентации при выходе из игры
                  OrientationManager.shared.isHorizontalLock = false
              }

    
}
    
    func updateLevelsData() {
        gamePoints = levelsDataArray[levelNumber - 1].capital
        goal = levelsDataArray[levelNumber - 1].goal
        elapsedTime = levelsDataArray[levelNumber - 1].time
    }

    func showSubView() {
        withAnimation(Animation.easeInOut(duration: 0.3)) {
            blackOpacity = 0.4
        }
    }
    
    func hideSubView() {
        withAnimation(Animation.easeInOut(duration: 0.3)) {
            blackOpacity = 0
        }
    }
    
    func showUpgradeView() {
        showUpgradeGarage = true
        withAnimation(Animation.easeInOut(duration: 0.3)) {
            blackOpacity = 0.4
        }
    }
    
    func hideUpgradeView() {
        withAnimation(Animation.easeInOut(duration: 0.3)) {
            blackOpacity = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showUpgradeGarage = false
            selectedBuilding = nil
        }
    }
    
    func secondsToTimeString(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
        func showCargoLossEffect(penalty: Int, row: Int, column: Int) {
        let effect = CargoLossEffect(penalty: penalty, row: row, column: column)
        cargoLosses.append(effect)

        // Анимация исчезновения через 1 секунду
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeOut(duration: 0.5)) {
                if let index = cargoLosses.firstIndex(where: { $0.id == effect.id }) {
                    cargoLosses[index].opacity = 0.0
                }
            }

            // Удаляем эффект через 1.5 секунды
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                cargoLosses.removeAll { $0.id == effect.id }
            }
        }
    }
    
    func startGameTimer() {
        guard !gameStarted else { return }
        
        gameStarted = true
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if elapsedTime > 0 {
                elapsedTime -= 1
            } else {
                stopGameTimer()
            }
        }
    }
    
    func stopGameTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
        
        // Останавливаем спавн машинок когда время закончилось
        carManager.stopSpawning()
        print("⏰ Время истекло - спавн машинок остановлен!")
    }
    
    func restartGame() {
        // Останавливаем таймер
        stopGameTimer()
        
        // Сбрасываем состояние игры
        gameStarted = false
        updateLevelsData()
        
        // Очищаем игровое поле
        gameField.clearField()
        
        // Останавливаем все машинки
        carManager.clearAllCars()
        
        // Закрываем все модальные окна
        selectHouse = false
        selectRoad = false
        showUpgradeGarage = false
        selectedBuilding = nil
        blackOpacity = 0
        
        // Очищаем эффекты штрафа
        cargoLosses.removeAll()
        
        isStartLevelFrameShown = true
    }
}

// Структура для эффекта потери груза
struct CargoLossEffect: Identifiable {
    let id = UUID()
    let penalty: Int
    let row: Int
    let column: Int
    var opacity: Double = 1.0
}

#Preview {
    Game()
}
