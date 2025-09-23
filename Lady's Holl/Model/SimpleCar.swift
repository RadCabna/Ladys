//
//  SimpleCar.swift
//  Lady's Holl
//
//  Created by AI Assistant on 22.09.2025.
//

import SwiftUI

// Стоимость груза за невыгрузку
let CARGO_PENALTY = 15

// Максимально простая структура машинки
struct SimpleCar: Identifiable {
    let id = UUID()
    var xOffset: CGFloat = 0
    var yOffset: CGFloat = 0
    var opacity: Double = 0.0
    var rotation: Double = 0.0 // Угол поворота в градусах
    var path: [(row: Int, column: Int)] = [] // Свой путь для каждой машинки
    var currentStepIndex: Int = 0 // Текущий шаг машинки
    var hasCargoLoad: Bool = true // Наличие груза (true - загружена, false - пустая)
    var xScale: CGFloat = 1.0 // Масштаб по X для анимации
    var yScale: CGFloat = 1.0 // Масштаб по Y для анимации
}

// Максимально простый менеджер
class SimpleCarManager: ObservableObject {
    @Published var cars: [SimpleCar] = []
    
    weak var gameField: GameField?
    let cellSize: CGFloat = UIScreen.main.bounds.height * 0.06
    private var carSpawnTimer: Timer?
    private var hasActivePath = false
    private var activeCarOperations: Set<UUID> = [] // Отслеживаем активные операции машинок
    private var carAnimationTimer: Timer? // Таймер для анимации машинок
    
    // Callback для штрафа за невыгруженный груз
    var onCargoLoss: ((Int, Int, Int) -> Void)? // penalty, row, column
    
    // Функция для проверки активности игры (передается из Game.swift)
    var isGameActive: (() -> Bool)?
    
    func addTestCar() {
        var car = SimpleCar()
        car.xOffset = 100
        car.yOffset = 100
        self.cars.append(car)
        
        // Регистрируем машинку как активную при создании
        registerCarOperation(car.id)
        
        // Плавное появление
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeIn(duration: 1.0)) {
                if let index = self.cars.firstIndex(where: { $0.id == car.id }) {
                    self.cars[index].opacity = 1.0
                }
            }
        }
        
        // Движение машинки через 2 секунды
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Проверяем что машинка всё ещё активна
            guard self.isCarActive(car.id) else {
                print("⏹️ [ID:\(car.id.uuidString.prefix(8))] Старт тестового движения отменён - машинка неактивна")
                return
            }
            self.moveTestCar(carID: car.id)
        }
    }
    
    private func moveTestCar(carID: UUID) {
        guard let index = cars.firstIndex(where: { $0.id == carID }) else { return }
        
        // Движение вниз на 200 пикселей
        withAnimation(.linear(duration: 3.0)) {
            cars[index].yOffset += 200
        }
        
        // Удаляем машинку через 4 секунды
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeOut(duration: 1.0)) {
                if let index = self.cars.firstIndex(where: { $0.id == carID }) {
                    self.cars[index].opacity = 0.0
                }
            }
            
            // Удаляем из массива
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.cars.removeAll { $0.id == carID }
                
                // Останавливаем анимацию если машинок не осталось
                if self.cars.isEmpty {
                    self.stopCarAnimation()
                }
            }
        }
    }
    
    // Создание машинки на дороге
    func addCarOnRoad() {
        guard let gameField = gameField else {
            print("❌ GameField не установлен")
            return
        }
        
        // Проверяем есть ли непрерывная дорога от верха до низа
        guard let roadPath = findContinuousRoadPath(gameField: gameField) else {
            print("🚧 Дорога еще не готова - нет непрерывного пути")
            stopCarSpawning() // Останавливаем спавн если дорога разрушена
            return
        }
        
        let roadPos = roadPath.first!
        print("✅ Найден непрерывный путь длиной \(roadPath.count) клеток")
        
        // Запускаем поток машинок, если еще не запущен
        startCarSpawning()
        
        // Создаем первую машинку сразу
        spawnNewCar()
    }
    
    private func startCarMovement(carID: UUID) {
        guard let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return }
        
        let car = self.cars[carIndex]
        print("🚗 [ID:\(carID.uuidString.prefix(8))] Начинаем движение по пути из \(car.path.count) точек")
        
        // Двигаемся по пути пошагово
        moveCarToNextStep(carID: carID)
    }
    
    private func moveCarToNextStep(carID: UUID) {
        guard let gameField = gameField,
              let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return }
        
        // Проверяем что машинка активна (первая проверка)
        guard isCarActive(carID) else {
            print("⏹️ [ID:\(carID.uuidString.prefix(8))] Машинка неактивна, прекращаем движение")
            return
        }
        
        let car = self.cars[carIndex]
        let currentStepIndex = car.currentStepIndex
        let path = car.path
        
        // Проверяем что машинка не помечена для удаления (дополнительная проверка)
        guard currentStepIndex != Int.max else {
            print("⏹️ [ID:\(carID.uuidString.prefix(8))] Машинка помечена для удаления, прекращаем движение")
            return
        }
        
        // Проверяем что не дошли до конца пути
        guard currentStepIndex < path.count else {
            print("🏁 [ID:\(carID.uuidString.prefix(8))] Машинка достигла конца пути")
            
            // Проверяем есть ли невыгруженный груз
            if let carData = getCarSafely(by: carID), carData.car.hasCargoLoad {
                print("💸 [ID:\(carID.uuidString.prefix(8))] Машинка покинула поле с грузом! Штраф: -\(CARGO_PENALTY)")
                
                // Берем последнюю клетку из пути машинки
                let lastPosition = carData.car.path.last ?? (row: 9, column: 3)
                handleCargoLoss(carID: carID, row: lastPosition.row, column: lastPosition.column)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.removeCarWithAnimation(carID: carID)
            }
            return
        }
        
        let targetPoint = path[currentStepIndex]
        
        // Проверяем, если это первый шаг и машинка уже на стартовой позиции
        if currentStepIndex == 0 {
            let gridWidth = CGFloat(gameField.columns) * cellSize
            let gridHeight = CGFloat(gameField.rows) * cellSize
            let expectedX = CGFloat(targetPoint.column) * cellSize - gridWidth / 2 + cellSize / 2
            let expectedY = CGFloat(targetPoint.row) * cellSize - gridHeight / 2 + cellSize / 2
            
            // Если машинка уже в правильной позиции, переходим к следующему шагу
            if abs(self.cars[carIndex].xOffset - expectedX) < 1.0 && 
               abs(self.cars[carIndex].yOffset - expectedY) < 1.0 {
                print("🚗 [ID:\(carID.uuidString.prefix(8))] Машинка уже в стартовой позиции, переходим к следующему шагу")
                if self.cars[carIndex].currentStepIndex != Int.max {
                    self.cars[carIndex].currentStepIndex += 1
                    self.moveCarToNextStep(carID: carID)
                }
                return
            }
        }
        
        // Сначала двигаемся к текущей позиции (как обычно)
        // Рассчитываем направление и поворот
        let rotation = calculateRotation(path: path, currentIndex: currentStepIndex)
        
        // Рассчитываем позицию
        let gridWidth = CGFloat(gameField.columns) * cellSize
        let gridHeight = CGFloat(gameField.rows) * cellSize
        
        let cellX = CGFloat(targetPoint.column) * cellSize
        let cellY = CGFloat(targetPoint.row) * cellSize
        
        let targetX = round(cellX - gridWidth / 2 + cellSize / 2)
        let targetY = round(cellY - gridHeight / 2 + cellSize / 2)
        
        let currentX = self.cars[carIndex].xOffset
        let currentY = self.cars[carIndex].yOffset
        let deltaX = targetX - currentX
        let deltaY = targetY - currentY
        
        // Определяем скорость движения на основе типа дороги
        let roadType = gameField.cells[targetPoint.row][targetPoint.column].roadType ?? .sand
        let movementDuration = roadType.speed
        let rotationDuration = roadType.rotationSpeed
        
        print("🚗 [ID:\(carID.uuidString.prefix(8))] Шаг \(currentStepIndex + 1)/\(path.count): едем к (\(targetPoint.row), \(targetPoint.column)), поворот: \(rotation)°")
        print("📍 [ID:\(carID.uuidString.prefix(8))] Позиция: (\(currentX), \(currentY)) → (\(targetX), \(targetY)), сдвиг: (\(deltaX), \(deltaY))")
        print("🏎️ [ID:\(carID.uuidString.prefix(8))] Дорога: \(roadType.name), движение: \(movementDuration)с, поворот: \(rotationDuration)с")
        
        // Анимация движения с учетом скорости дороги
        withAnimation(.linear(duration: movementDuration)) {
            _ = updateCarSafely(carID: carID) { car in
                car.xOffset = targetX
                car.yOffset = targetY
            }
        }
        
        // Анимация поворота только если направление изменилось (с учетом скорости дороги)
        let currentRotation = self.cars[carIndex].rotation
        if abs(currentRotation - rotation) > 0.1 { // Есть изменение
            print("🔄 [ID:\(carID.uuidString.prefix(8))] Поворачиваем с \(currentRotation)° на \(rotation)° за \(rotationDuration)с")
            withAnimation(.linear(duration: rotationDuration)) {
                _ = updateCarSafely(carID: carID) { car in
                    car.rotation = rotation
                }
            }
        } else {
            print("➡️ [ID:\(carID.uuidString.prefix(8))] Поворот не нужен (уже \(currentRotation)°)")
        }
        
        // После движения проверяем есть ли рядом дорога здания (используем время движения)
        DispatchQueue.main.asyncAfter(deadline: .now() + movementDuration) {
            // Проверяем что машинка всё ещё активна
            guard self.isCarActive(carID) else {
                print("⏹️ [ID:\(carID.uuidString.prefix(8))] Операция отменена - машинка неактивна")
                return
            }
            
            if let buildingRoadPosition = self.findNearbyBuildingRoad(gameField: gameField, currentPosition: targetPoint) {
                // Проверяем заполненность здания и наличие груза
                if let building = gameField.findBuildingByRoadPosition(row: buildingRoadPosition.row, column: buildingRoadPosition.column),
                   let carIndex = self.cars.firstIndex(where: { $0.id == carID }) {
                    
                    let car = self.cars[carIndex]
                    print("🔍 [ID:\(carID.uuidString.prefix(8))] Найдено здание \(building.type.name) с заполненностью \(building.currentCapacity)/\(building.maxCapacity)")
                    print("📦 [ID:\(carID.uuidString.prefix(8))] Машинка \(car.hasCargoLoad ? "с грузом 📦" : "пустая 📭")")
                    
                    if car.hasCargoLoad && building.currentCapacity < building.maxCapacity {
                        print("🏠 [ID:\(carID.uuidString.prefix(8))] Приехали напротив здания! Заезжаем для разгрузки... (\(building.currentCapacity)/\(building.maxCapacity))")
                        self.visitBuildingFromCurrentPosition(carID: carID, currentPos: targetPoint, buildingRoadPos: buildingRoadPosition)
                    } else if !car.hasCargoLoad {
                        print("📭 [ID:\(carID.uuidString.prefix(8))] Машинка пустая, проезжаем мимо здания")
                        // Продолжаем обычное движение
                        if self.updateCarSafely(carID: carID, update: { car in
                            if car.currentStepIndex != Int.max {
                                car.currentStepIndex += 1
                            }
                        }) {
                            self.moveCarToNextStep(carID: carID)
                        }
                    } else {
                        print("🚫 [ID:\(carID.uuidString.prefix(8))] Здание заполнено (\(building.currentCapacity)/\(building.maxCapacity)), проезжаем мимо")
                        // Продолжаем обычное движение
                        if self.updateCarSafely(carID: carID, update: { car in
                            if car.currentStepIndex != Int.max {
                                car.currentStepIndex += 1
                            }
                        }) {
                            self.moveCarToNextStep(carID: carID)
                        }
                    }
                } else {
                    print("❌ [ID:\(carID.uuidString.prefix(8))] Здание не найдено по позиции дороги (\(buildingRoadPosition.row), \(buildingRoadPosition.column))")
                    // Продолжаем обычное движение
                    if self.updateCarSafely(carID: carID, update: { car in
                        if car.currentStepIndex != Int.max {
                            car.currentStepIndex += 1
                        }
                    }) {
                        self.moveCarToNextStep(carID: carID)
                    }
                }
            } else {
                // Продолжаем обычное движение
                if self.updateCarSafely(carID: carID, update: { car in
                    if car.currentStepIndex != Int.max {
                        car.currentStepIndex += 1
                    }
                }) {
                    self.moveCarToNextStep(carID: carID)
                }
            }
        }
        

    }
    
    private func calculateRotation(path: [(row: Int, column: Int)], currentIndex: Int) -> Double {
        // Если это первая точка, смотрим направление ко второй
        if currentIndex == 0 && path.count > 1 {
            let current = path[0]
            let next = path[1]
            return rotationForDirection(from: current, to: next)
        }
        
        // Если не первая точка, смотрим направление от предыдущей к текущей
        if currentIndex > 0 {
            let previous = path[currentIndex - 1]
            let current = path[currentIndex]
            return rotationForDirection(from: previous, to: current)
        }
        
        // По умолчанию - смотрим вниз
        return 0.0
    }
    
    private func rotationForDirection(from: (row: Int, column: Int), to: (row: Int, column: Int)) -> Double {
        let deltaRow = to.row - from.row
        let deltaColumn = to.column - from.column
        
        // Определяем направление
        if deltaRow > 0 && deltaColumn == 0 {
            return 0.0      // Вниз (базовое направление машинки)
        } else if deltaRow < 0 && deltaColumn == 0 {
            return 180.0    // Вверх
        } else if deltaRow == 0 && deltaColumn > 0 {
            return -90.0     // Вправо
        } else if deltaRow == 0 && deltaColumn < 0 {
            return 90.0    // Влево (или 270)
        } else {
            return 0.0      // Диагональ или одинаковые точки - по умолчанию вниз
        }
    }
    
    // Проверяем активна ли машинка
    private func isCarActive(_ carID: UUID) -> Bool {
        guard let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return false }
        return self.cars[carIndex].currentStepIndex != Int.max && activeCarOperations.contains(carID)
    }
    
    // Безопасное получение машинки по ID
    private func getCarSafely(by carID: UUID) -> (car: SimpleCar, index: Int)? {
        guard let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return nil }
        return (car: self.cars[carIndex], index: carIndex)
    }
    
    // Безопасное обновление машинки по ID
    private func updateCarSafely(carID: UUID, update: (inout SimpleCar) -> Void) -> Bool {
        guard let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return false }
        update(&self.cars[carIndex])
        return true
    }
    
    // Регистрируем машинку как активную
    private func registerCarOperation(_ carID: UUID) {
        activeCarOperations.insert(carID)
    }
    
    // Отменяем все операции машинки
    private func cancelCarOperations(_ carID: UUID) {
        activeCarOperations.remove(carID)
    }
    
    // MARK: - Анимация машинок
    
    private func startCarAnimation() {
        guard carAnimationTimer == nil else { return }
        
        carAnimationTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
            self.animateAllCars()
        }
    }
    
    private func stopCarAnimation() {
        carAnimationTimer?.invalidate()
        carAnimationTimer = nil
        
        // Сбрасываем масштаб всех машинок
        for i in 0..<cars.count {
            cars[i].xScale = 1.0
            cars[i].yScale = 1.0
        }
    }
    
    private func animateAllCars() {
        for i in 0..<cars.count {
            let carID = cars[i].id
            guard isCarActive(carID) else { continue }
            
            // Анимация "подпрыгивания"
            withAnimation(.easeInOut(duration: 0.1)) {
                cars[i].xScale = 1.1
                cars[i].yScale = 0.95
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                guard i < self.cars.count, self.cars[i].id == carID else { return }
                
                withAnimation(.easeInOut(duration: 0.1)) {
                    self.cars[i].xScale = 1.0
                    self.cars[i].yScale = 1.0
                }
            }
        }
    }
    
    private func removeCarWithAnimation(carID: UUID) {
        print("🗑️ [ID:\(carID.uuidString.prefix(8))] Начинаем удаление машинки")
        
        // Отменяем все активные операции этой машинки
        cancelCarOperations(carID)
        
        // Сразу помечаем машинку как удаляемую, чтобы остановить её движение
        if let index = self.cars.firstIndex(where: { $0.id == carID }) {
            self.cars[index].currentStepIndex = Int.max // Помечаем как завершённую
        }
        
        withAnimation(.easeOut(duration: 1.0)) {
            if let index = self.cars.firstIndex(where: { $0.id == carID }) {
                self.cars[index].opacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.cars.removeAll { $0.id == carID }
            print("🗑️ [ID:\(carID.uuidString.prefix(8))] Машинка удалена")
            
            // Останавливаем анимацию если машинок не осталось
            if self.cars.isEmpty {
                self.stopCarAnimation()
            }
        }
    }
    
    // Поиск непрерывного пути от верха до низа
    private func findContinuousRoadPath(gameField: GameField) -> [(row: Int, column: Int)]? {
        // Ищем стартовые точки в верхней строке
        for column in 0..<gameField.columns {
            if case .road = gameField.cells[0][column].content {
                // Пробуем построить путь от этой точки
                var path: [(row: Int, column: Int)] = []
                if findPathRecursive(
                    gameField: gameField,
                    currentRow: 0,
                    currentColumn: column,
                    path: &path,
                    visited: Set<String>()
                ) {
                    return path
                }
            }
        }
        return nil
    }
    
    private func findPathRecursive(
        gameField: GameField,
        currentRow: Int,
        currentColumn: Int,
        path: inout [(row: Int, column: Int)],
        visited: Set<String>
    ) -> Bool {
        // Проверяем границы
        guard currentRow >= 0 && currentRow < gameField.rows &&
              currentColumn >= 0 && currentColumn < gameField.columns else {
            return false
        }
        
        // Проверяем что это дорога
        guard case .road = gameField.cells[currentRow][currentColumn].content else {
            return false
        }
        
        let key = "\(currentRow),\(currentColumn)"
        guard !visited.contains(key) else {
            return false
        }
        
        // Добавляем в путь
        path.append((row: currentRow, column: currentColumn))
        var newVisited = visited
        newVisited.insert(key)
        
        // Если достигли низа - успех!
        if currentRow == gameField.rows - 1 {
            return true
        }
        
        // Пробуем идти вниз, влево, вправо (приоритет вниз)
        let directions = [
            (1, 0),  // вниз
            (0, -1), // влево
            (0, 1)   // вправо
        ]
        
        for (dRow, dCol) in directions {
            if findPathRecursive(
                gameField: gameField,
                currentRow: currentRow + dRow,
                currentColumn: currentColumn + dCol,
                path: &path,
                visited: newVisited
            ) {
                return true
            }
        }
        
        // Если не нашли путь - убираем из пути
        path.removeLast()
        return false
    }
    
    // Поиск дороги здания рядом с текущей позицией
    private func findNearbyBuildingRoad(gameField: GameField, currentPosition: (row: Int, column: Int)) -> (row: Int, column: Int)? {
        let directions = [
            (-1, 0), (1, 0),  // вверх, вниз
            (0, -1), (0, 1)   // влево, вправо
        ]
        
        for (dRow, dCol) in directions {
            let checkRow = currentPosition.row + dRow
            let checkColumn = currentPosition.column + dCol
            
            // Проверяем границы
            guard checkRow >= 0 && checkRow < gameField.rows &&
                  checkColumn >= 0 && checkColumn < gameField.columns else {
                continue
            }
            
            // Проверяем что это дорога здания (asphalt и вертикальная)
            if case .road(let type, let isVertical) = gameField.cells[checkRow][checkColumn].content,
               type == .asphalt && isVertical {
                return (row: checkRow, column: checkColumn)
            }
        }
        
        return nil
    }
    

    // Посещение здания из текущей позиции (когда машинка уже напротив)
    private func visitBuildingFromCurrentPosition(carID: UUID, currentPos: (row: Int, column: Int), buildingRoadPos: (row: Int, column: Int)) {
        guard let gameField = gameField,
              let carIndex = self.cars.firstIndex(where: { $0.id == carID }) else { return }
        
        // Последняя проверка заполненности и груза перед поездкой к зданию
        guard let building = gameField.findBuildingByRoadPosition(row: buildingRoadPos.row, column: buildingRoadPos.column),
              let carIndex = self.cars.firstIndex(where: { $0.id == carID }),
              building.currentCapacity < building.maxCapacity,
              self.cars[carIndex].hasCargoLoad else {
            print("🚫 [ID:\(carID.uuidString.prefix(8))] Не можем заехать (здание заполнено или машинка пустая), продолжаем движение")
            // Продолжаем обычное движение
            if let carIndex = self.cars.firstIndex(where: { $0.id == carID }),
               self.cars[carIndex].currentStepIndex != Int.max {
                self.cars[carIndex].currentStepIndex += 1
                self.moveCarToNextStep(carID: carID)
            }
            return
        }
        
        // Рассчитываем позицию дороги здания
        let gridWidth = CGFloat(gameField.columns) * cellSize
        let gridHeight = CGFloat(gameField.rows) * cellSize
        
        let buildingX = round(CGFloat(buildingRoadPos.column) * cellSize - gridWidth / 2 + cellSize / 2)
        let buildingY = round(CGFloat(buildingRoadPos.row) * cellSize - gridHeight / 2 + cellSize / 2)
        
        // Рассчитываем поворот к дороге здания
        let turnRotation = rotationForDirection(from: currentPos, to: buildingRoadPos)
        
        // Определяем скорость движения к зданию (используем дорогу здания)
        let buildingRoadType = gameField.cells[buildingRoadPos.row][buildingRoadPos.column].roadType ?? .asphalt
        let buildingMovementDuration = buildingRoadType.speed
        let buildingRotationDuration = buildingRoadType.rotationSpeed
        
        print("🏠 [ID:\(carID.uuidString.prefix(8))] Поворачиваем к зданию на \(turnRotation)° и едем к (\(buildingRoadPos.row), \(buildingRoadPos.column)) (заполненность: \(building.currentCapacity)/\(building.maxCapacity))")
        print("🏠 [ID:\(carID.uuidString.prefix(8))] Дорога к зданию: \(buildingRoadType.name), движение: \(buildingMovementDuration)с, поворот: \(buildingRotationDuration)с")
        
        // Шаг 1: Поворачиваем к зданию и едем туда
        withAnimation(.linear(duration: buildingRotationDuration)) {
            _ = updateCarSafely(carID: carID) { car in
                car.rotation = turnRotation
            }
        }
        
        withAnimation(.linear(duration: buildingMovementDuration)) {
            _ = updateCarSafely(carID: carID) { car in
                car.xOffset = buildingX
                car.yOffset = buildingY
            }
        }
        
        // Шаг 2: Стоим 2 секунды и увеличиваем наполненность (используем время движения к зданию)
        DispatchQueue.main.asyncAfter(deadline: .now() + buildingMovementDuration) {
            // Проверяем что машинка всё ещё активна
            guard self.isCarActive(carID) else {
                print("⏹️ [ID:\(carID.uuidString.prefix(8))] Операция в здании отменена - машинка неактивна")
                return
            }
            
            print("🏠 [ID:\(carID.uuidString.prefix(8))] Стоим у здания 2 секунды...")
            
            // Повторно проверяем заполненность здания и наличие груза перед наполнением
            if let building = gameField.findBuildingByRoadPosition(row: buildingRoadPos.row, column: buildingRoadPos.column),
               let carData = self.getCarSafely(by: carID),
               building.currentCapacity < building.maxCapacity,
               carData.car.hasCargoLoad {
                
                // Разгружаем машинку
                _ = self.updateCarSafely(carID: carID) { car in
                    car.hasCargoLoad = false
                }
                print("📦 [ID:\(carID.uuidString.prefix(8))] Разгружаем груз! Машинка теперь пустая 📭")
                
                // Увеличиваем наполненность здания
                gameField.fillBuilding(at: buildingRoadPos.row, column: buildingRoadPos.column)
            } else {
                print("🚫 [ID:\(carID.uuidString.prefix(8))] Не можем разгрузиться (здание заполнено или машинка пустая)")
            }
            
            // Шаг 3: Разворачиваемся и возвращаемся на дорогу
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [self] in
                // Проверяем что машинка всё ещё активна
                guard self.isCarActive(carID) else {
                    print("⏹️ [ID:\(carID.uuidString.prefix(8))] Возврат из здания отменён - машинка неактивна")
                    return
                }
                
                let returnRotation = self.rotationForDirection(from: buildingRoadPos, to: currentPos)
                
                // Позиция возврата на основную дорогу (точные координаты)
                let returnX = round(CGFloat(currentPos.column) * self.cellSize - gridWidth / 2 + self.cellSize / 2)
                let returnY = round(CGFloat(currentPos.row) * self.cellSize - gridHeight / 2 + self.cellSize / 2)
                
                print("📍 [ID:\(carID.uuidString.prefix(8))] Возврат: здание (\(buildingRoadPos.row), \(buildingRoadPos.column)) → дорога (\(currentPos.row), \(currentPos.column))")
                print("🎯 [ID:\(carID.uuidString.prefix(8))] Целевые координаты возврата: (\(returnX), \(returnY))")
                
                // Определяем скорость возврата (используем основную дорогу)
                let returnRoadType = gameField.cells[currentPos.row][currentPos.column].roadType ?? .sand
                let returnMovementDuration = returnRoadType.speed
                let returnRotationDuration = returnRoadType.rotationSpeed
                
                print("🏠 [ID:\(carID.uuidString.prefix(8))] Разворачиваемся на \(returnRotation)° и возвращаемся на дорогу")
                print("🏠 [ID:\(carID.uuidString.prefix(8))] Дорога возврата: \(returnRoadType.name), движение: \(returnMovementDuration)с, поворот: \(returnRotationDuration)с")
                
                // Разворот
                withAnimation(.linear(duration: returnRotationDuration)) {
                    _ = self.updateCarSafely(carID: carID) { car in
                        car.rotation = returnRotation
                    }
                }
                
                // Возврат на дорогу
                withAnimation(.linear(duration: returnMovementDuration)) {
                    _ = self.updateCarSafely(carID: carID) { car in
                        car.xOffset = returnX
                        car.yOffset = returnY
                    }
                    print("✅ [ID:\(carID.uuidString.prefix(8))] Установлена позиция возврата: (\(returnX), \(returnY))")
                }
                
                // Продолжаем движение по основному пути (используем время возврата)
                DispatchQueue.main.asyncAfter(deadline: .now() + returnMovementDuration) {
                    // Проверяем что машинка всё ещё активна
                    guard self.isCarActive(carID) else {
                        print("⏹️ [ID:\(carID.uuidString.prefix(8))] Продолжение движения отменено - машинка неактивна")
                        return
                    }
                    
                    // Устанавливаем правильную ориентацию для продолжения пути
                    guard let carData = self.getCarSafely(by: carID),
                          carData.car.currentStepIndex != Int.max else { return }
                    
                    let car = carData.car
                    let nextStepIndex = car.currentStepIndex + 1
                    
                    if nextStepIndex < car.path.count {
                        // Рассчитываем направление от текущей позиции к следующей
                        let correctRotation = self.rotationForDirection(from: currentPos, to: car.path[nextStepIndex])
                        print("🔧 [ID:\(carID.uuidString.prefix(8))] Исправляем ориентацию после здания: \(car.rotation)° -> \(correctRotation)°")
                        
                        // Используем скорость поворота основной дороги для коррекции ориентации
                        withAnimation(.linear(duration: returnRotationDuration)) {
                            _ = self.updateCarSafely(carID: carID) { car in
                                car.rotation = correctRotation
                            }
                        }
                    } else {
                        // Если нет следующего шага, просто устанавливаем поворот без анимации
                        if let nextRotation = car.path.last {
                            let correctRotation = self.rotationForDirection(from: currentPos, to: nextRotation)
                            _ = self.updateCarSafely(carID: carID) { car in
                                car.rotation = correctRotation
                            }
                        }
                    }
                    
                    // Увеличиваем индекс шага
                    _ = self.updateCarSafely(carID: carID) { car in
                        car.currentStepIndex += 1
                    }
                    self.moveCarToNextStep(carID: carID)
                }
            }
        }
    }
    
    // Запуск постоянного спавна машинок
    private func startCarSpawning() {
        guard carSpawnTimer == nil else { return } // Уже запущен
        
        // Проверяем активность игры
        guard isGameActive?() != false else {
            print("⏰ Игра неактивна - спавн машинок не запускается")
            return
        }
        
        hasActivePath = true
        let spawnInterval = calculateSpawnInterval()
        print("🚀 Запускаем поток машинок каждые \(spawnInterval) секунд")
        
        carSpawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            // Проверяем активность игры перед спавном каждой машинки
            guard self?.isGameActive?() != false else {
                print("⏰ Игра завершена - останавливаем спавн")
                self?.stopCarSpawning()
                return
            }
            self?.spawnNewCar()
        }
    }
    
    // Расчет интервала спавна на основе уровня зданий
    private func calculateSpawnInterval() -> TimeInterval {
        guard let gameField = gameField else { return 5.0 } // По умолчанию
        
        // Находим максимальный уровень среди всех зданий
        let maxBuildingLevel = gameField.buildings.map { $0.level }.max() ?? 1
        
        // Базовый интервал 5 секунд, уменьшается с ростом уровня
        let baseInterval: TimeInterval = 5.0
        let levelMultiplier = 1.0 - (Double(maxBuildingLevel - 1) * 0.3) // Уменьшение на 30% за каждый уровень
        let finalInterval = max(baseInterval * levelMultiplier, 1.0) // Минимум 1 секунда
        
        print("🏗️ Макс. уровень зданий: \(maxBuildingLevel), интервал спавна: \(finalInterval)с")
        return finalInterval
    }
    
    // Остановка спавна машинок
    private func stopCarSpawning() {
        carSpawnTimer?.invalidate()
        carSpawnTimer = nil
        hasActivePath = false
        print("🛑 Остановлен поток машинок")
        
        // Останавливаем анимацию
        stopCarAnimation()
    }
    
    // Публичный метод для остановки спавна (вызывается из Game.swift)
    func stopSpawning() {
        stopCarSpawning()
    }
    
    // Обновление интервала спавна (вызывается при изменении уровня зданий)
    func updateSpawnInterval() {
        guard hasActivePath else { return } // Спавн не активен
        
        // Останавливаем текущий таймер
        carSpawnTimer?.invalidate()
        carSpawnTimer = nil
        
        // Запускаем с новым интервалом
        let spawnInterval = calculateSpawnInterval()
        print("🔄 Обновляем интервал спавна: \(spawnInterval)с")
        
        carSpawnTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { [weak self] _ in
            self?.spawnNewCar()
        }
    }
    
    // Создание одной новой машинки
    private func spawnNewCar() {
        guard let gameField = gameField else { return }
        
        // Проверяем что дорога все еще существует
        guard let roadPath = findContinuousRoadPath(gameField: gameField) else {
            print("🚧 Дорога исчезла - останавливаем спавн")
            stopCarSpawning()
            return
        }
        
        let roadPos = roadPath.first!
        
        // Создаем машинку в правильной позиции
        var car = SimpleCar()
        
        // Сохраняем путь для этой машинки
        car.path = roadPath
        car.currentStepIndex = 0
        
        // Рассчитываем смещение от центра сетки
        let gridWidth = CGFloat(gameField.columns) * cellSize
        let gridHeight = CGFloat(gameField.rows) * cellSize
        
        // Позиция от левого верхнего угла сетки
        let cellX = CGFloat(roadPos.column) * cellSize
        let cellY = CGFloat(roadPos.row) * cellSize
        
        // Смещение от центра экрана (сетка центрирована) - округляем координаты
        car.xOffset = round(cellX - gridWidth / 2 + cellSize / 2)
        car.yOffset = round(cellY - gridHeight / 2 + cellSize / 2)
        
        // Устанавливаем правильную начальную ориентацию
        if roadPath.count > 1 {
            car.rotation = rotationForDirection(from: roadPath[0], to: roadPath[1])
        } else {
            car.rotation = 0.0 // Вниз по умолчанию
        }
        
        self.cars.append(car)
        
        // Регистрируем машинку как активную при создании
        registerCarOperation(car.id)
        
        // Запускаем анимацию при создании первой машинки
        if cars.count == 1 {
            startCarAnimation()
        }
        
        print("🚗 Новая машинка создана: column=\(roadPos.column), row=\(roadPos.row)")
        print("📍 Начальная позиция: (\(car.xOffset), \(car.yOffset))")
        print("📦 Машинка загружена грузом: \(car.hasCargoLoad ? "ДА 📦" : "НЕТ 📭")")
        
        // Плавное появление
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeIn(duration: 1.0)) {
                if let index = self.cars.firstIndex(where: { $0.id == car.id }) {
                    self.cars[index].opacity = 1.0
                }
            }
        }
        
        // Регистрируем машинку как активную при создании
        registerCarOperation(car.id)
        
        // Движение по дорогам
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Проверяем что машинка всё ещё активна
            guard self.isCarActive(car.id) else {
                print("⏹️ [ID:\(car.id.uuidString.prefix(8))] Старт движения отменён - машинка неактивна")
                return
            }
            self.startCarMovement(carID: car.id)
        }
    }
    
    // Обработка потери груза
    private func handleCargoLoss(carID: UUID, row: Int, column: Int) {
        onCargoLoss?(CARGO_PENALTY, row, column)
    }
    
    // Очистка всех машинок (для рестарта игры)
    func clearAllCars() {
        stopCarSpawning()
        
        // Отменяем все активные операции
        for carID in activeCarOperations {
            cancelCarOperations(carID)
        }
        
        // Очищаем массив машинок
        cars.removeAll()
        
        // Сбрасываем состояние
        hasActivePath = false
        activeCarOperations.removeAll()
    }
    
    // Очистка ресурсов
    deinit {
        stopCarSpawning()
    }
} 
