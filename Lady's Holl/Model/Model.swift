//
//  Model.swift
//  Lady's Holl
//
//  Created by Алкександр Степанов on 17.09.2025.
//

import Foundation
import SwiftUI

struct Selectable: Equatable {
    var name: String
    var image: String
    var cost: Int
    var subText = ""
}

struct LevelsData {
    var capital: Int
    var time: Int
    var goal: Int
}

// Структура здания с наполненностью
struct Building: Identifiable, Equatable {
    let id = UUID()
    let type: HouseType
    let row: Int
    let column: Int
    var currentCapacity: Int = 0
    var level: Int = 1 // Уровень здания (1, 2, 3)
    
    var maxCapacity: Int {
        return type.maxCapacity * level // Увеличиваем вместимость с уровнем
    }
    
    var fillPercentage: Double {
        return Double(currentCapacity) / Double(maxCapacity)
    }
    
    var isFull: Bool {
        return currentCapacity >= maxCapacity
    }
    
    var currentImage: String {
        switch type {
        case .garage:
            return "house1_\(level)"
        case .warehouse:
            return "house2_\(level)"
        case .hangar:
            return "house3_\(level)"
        }
    }
}

// Новые модели для игрового поля
enum CellContent: Equatable {
    case empty
    case road(type: RoadType, isVertical: Bool = false)
    case house(type: HouseType)
    case buildRect // Фундамент под зданием
}

enum RoadType: String, CaseIterable, Equatable {
    case sand = "roadRect1"
    case gravel = "roadRect2" 
    case asphalt = "roadRect3"
    
    var cost: Int {
        switch self {
        case .sand: return 10
        case .gravel: return 30
        case .asphalt: return 80
        }
    }
    
    var name: String {
        switch self {
        case .sand: return "Sand"
        case .gravel: return "Gravel"
        case .asphalt: return "Asphalt"
        }
    }
    
    var speed: Double {
        switch self {
        case .sand: return 1.2     // Медленно - песок
        case .gravel: return 0.8   // Быстрее - гравий
        case .asphalt: return 0.4  // Быстро - асфальт
        }
    }
    
    var rotationSpeed: Double {
        switch self {
        case .sand: return 0.6     // Медленный поворот - песок
        case .gravel: return 0.4   // Быстрее поворот - гравий
        case .asphalt: return 0.2  // Быстрый поворот - асфальт
        }
    }
}

enum HouseType: String, CaseIterable, Equatable {
    case garage = "house1_1"
    case warehouse = "house2_1"
    case hangar = "house3_1"
    
    var size: Int {
        switch self {
        case .garage: return 2    // 2x2
        case .warehouse: return 3 // 3x3
        case .hangar: return 4    // 4x4
        }
    }
    
    var cost: Int {
        switch self {
        case .garage: return 100
        case .warehouse: return 250
        case .hangar: return 500
        }
    }
    
    var name: String {
        switch self {
        case .garage: return "Garage"
        case .warehouse: return "Warehouse"
        case .hangar: return "Hangar"
        }
    }
    
    var maxCapacity: Int {
        switch self {
        case .garage: return 50
        case .warehouse: return 100
        case .hangar: return 150
        }
    }
}

struct GameCell: Identifiable {
    let id = UUID()
    let row: Int
    let column: Int
    var content: CellContent = .empty
    var houseOverlay: HouseType? = nil // Для отображения здания поверх buildRect
    var roadType: RoadType? = nil // Тип дороги для определения скорости
    
    // Экранные координаты для анимации машинок
    var screenPosition: CGPoint {
        let cellSize: CGFloat = UIScreen.main.bounds.height * 0.06
        return CGPoint(
            x: CGFloat(column) * cellSize,
            y: CGFloat(row) * cellSize
        )
    }
}

// Модель игрового поля
class GameField: ObservableObject {
    @Published var cells: [[GameCell]] = []
    @Published var selectedRoadType: RoadType?
    @Published var selectedHouseType: HouseType?
    @Published var isBuildingRoad: Bool = false
    @Published var isBuildingHouse: Bool = false
    @Published var hasBuilding: Bool = false // Есть ли здания на поле
    @Published var buildings: [Building] = [] // Список всех зданий
    @Published var isRoadCompleted = false // Дорога построена от начала до конца
    @Published var isUpgradingRoad = false // Режим апгрейда дороги
    @Published var upgradeRoadPosition: (row: Int, column: Int)? // Позиция кнопки апгрейда
    
    // Событие для создания машинки
    var onRoadBuilt: (() -> Void)?
    
    // Событие при изменении уровня здания
    var onBuildingLevelChanged: (() -> Void)?
    
    let rows = 10
    let columns = 7
    
    init() {
        generateField()
    }
    
    private func generateField() {
        cells = (0..<rows).map { row in
            (0..<columns).map { column in
                GameCell(row: row, column: column)
            }
        }
    }
    
    func selectRoad(_ roadType: RoadType) {
        selectedRoadType = roadType
        isBuildingRoad = true
        isBuildingHouse = false
    }
    
    func selectHouse(_ houseType: HouseType) {
        selectedHouseType = houseType
        isBuildingHouse = true
        isBuildingRoad = false
    }
    
    func buildRoad(at row: Int, column: Int, gamePoints: inout Int) -> Bool {
        guard isBuildingRoad,
              let roadType = selectedRoadType,
              row < rows,
              column < columns,
              hasBuilding,
              gamePoints >= roadType.cost else { return false }
        
        // Проверяем, что клетка пустая
        if case .empty = cells[row][column].content {
            cells[row][column].content = .road(type: roadType)
            cells[row][column].roadType = roadType // Сохраняем тип дороги
            gamePoints -= roadType.cost
            
            // Проверяем завершена ли дорога
            checkRoadCompletion()
            
            // Уведомляем о постройке дороги
            print("🚧 Дорога построена")
            onRoadBuilt?()
            
            return true
        }
        return false
    }
    
    func buildHouse(at row: Int, column: Int, gamePoints: inout Int) -> Bool {
        guard isBuildingHouse,
              let houseType = selectedHouseType,
              canPlaceHouse(houseType, at: row, column: column),
              gamePoints >= houseType.cost else { return false }
        
        let size = houseType.size
        
        // Размещаем buildRect на всех клетках здания
        for r in row..<(row + size) {
            for c in column..<(column + size) {
                cells[r][c].content = .buildRect
            }
        }
        
        // Размещаем здание только на главной клетке (левый верхний угол)
        cells[row][column].houseOverlay = houseType
        
        // Создаем объект здания с наполненностью
        let building = Building(type: houseType, row: row, column: column)
        buildings.append(building)
        
        // Автоматически строим дорогу рядом со зданием
        buildRoadNearHouse(at: row, column: column, houseSize: size)
        
        // Списываем очки
        gamePoints -= houseType.cost
        
        hasBuilding = true
        stopBuilding()
        
        // Уведомляем об изменении зданий (новое здание добавлено)
        onBuildingLevelChanged?()
        
        return true
    }
    
    private func canPlaceHouse(_ houseType: HouseType, at row: Int, column: Int) -> Bool {
        let size = houseType.size
        
        // Проверяем границы
        guard row + size <= rows,
              column + size <= columns else { return false }
        
        // Проверяем, что все клетки пустые
        for r in row..<(row + size) {
            for c in column..<(column + size) {
                if case .empty = cells[r][c].content {
                    continue
                } else {
                    return false
                }
            }
        }
        
        return true
    }
    
    private func buildRoadNearHouse(at row: Int, column: Int, houseSize: Int) {
        // Определяем, в какой части поля находится здание
        let isLeftSide = column < columns / 2
        
        if isLeftSide {
            // Здание слева - строим дорогу справа
            let roadColumn = column + houseSize
            if roadColumn < columns {
                let roadRow = row + houseSize / 2 // Середина здания
                if roadRow < rows, case .empty = cells[roadRow][roadColumn].content {
                    cells[roadRow][roadColumn].content = .road(type: .asphalt, isVertical: true)
                    cells[roadRow][roadColumn].roadType = .asphalt // Сохраняем тип дороги
                }
            }
        } else {
            // Здание справа - строим дорогу слева
            let roadColumn = column - 1
            if roadColumn >= 0 {
                let roadRow = row + houseSize / 2 // Середина здания
                if roadRow < rows, case .empty = cells[roadRow][roadColumn].content {
                    cells[roadRow][roadColumn].content = .road(type: .asphalt, isVertical: true)
                    cells[roadRow][roadColumn].roadType = .asphalt // Сохраняем тип дороги
                }
            }
        }
    }
    
    func stopBuilding() {
        isBuildingRoad = false
        isBuildingHouse = false
        selectedRoadType = nil
        selectedHouseType = nil
    }
    
    var canBuildRoads: Bool {
        return hasBuilding
    }
    
    func canAffordRoad(_ gamePoints: Int) -> Bool {
        guard let roadType = selectedRoadType else { return false }
        return gamePoints >= roadType.cost
    }
    
    func canAffordHouse(_ gamePoints: Int) -> Bool {
        guard let houseType = selectedHouseType else { return false }
        return gamePoints >= houseType.cost
    }
    
    // Увеличение наполненности здания по позиции дороги
    func fillBuilding(at row: Int, column: Int, amount: Int = 10) {
        // Находим здание по позиции дороги
        if let building = findBuildingByRoadPosition(row: row, column: column) {
            for i in 0..<buildings.count {
                if buildings[i].id == building.id {
                    let newCapacity = min(buildings[i].currentCapacity + amount, buildings[i].maxCapacity)
                    buildings[i].currentCapacity = newCapacity
                    
                    print("🏠 Здание наполнено: \(newCapacity)/\(buildings[i].maxCapacity)")
                    break
                }
            }
        }
    }
    
    // Найти здание по позиции дороги здания
    func findBuildingByRoadPosition(row: Int, column: Int) -> Building? {
        for building in buildings {
            let size = building.type.size
            
            // Проверяем все возможные позиции дорог рядом со зданием
            let roadPositions = [
                (building.row + size / 2, building.column + size),     // справа
                (building.row + size / 2, building.column - 1)        // слева
            ]
            
            for roadPos in roadPositions {
                if roadPos.0 == row && roadPos.1 == column {
                    return building
                }
            }
        }
        
        return nil
    }
    
    // Апгрейд здания
    func upgradeBuilding(_ updatedBuilding: Building) {
        if let index = buildings.firstIndex(where: { $0.id == updatedBuilding.id }) {
            buildings[index] = updatedBuilding
            // Уведомляем об изменении уровня здания
            onBuildingLevelChanged?()
        }
    }
    
    // Сброс здания (очистка capacity)
    func resetBuilding(_ resetBuilding: Building) {
        if let index = buildings.firstIndex(where: { $0.id == resetBuilding.id }) {
            buildings[index].currentCapacity = 0
        }
    }
    
    // Очистка всего игрового поля
        func clearField() {
        // Сбрасываем все ячейки
        for row in 0..<rows {
            for column in 0..<columns {
                cells[row][column].content = .empty
                cells[row][column].houseOverlay = nil
                cells[row][column].roadType = nil
            }
        }

        // Очищаем список зданий
        buildings.removeAll()

        // Сбрасываем состояние строительства
        isBuildingRoad = false
        isBuildingHouse = false
        hasBuilding = false
        selectedRoadType = nil
        selectedHouseType = nil
        isRoadCompleted = false
        isUpgradingRoad = false
        upgradeRoadPosition = nil
        
        // Сбрасываем callbacks
        onRoadBuilt = nil
        onBuildingLevelChanged = nil
    }
    
    // Проверка завершена ли дорога от начала до конца
    func checkRoadCompletion() {
        let roadPath = findContinuousRoadPath()
        isRoadCompleted = roadPath != nil
        
        // Если дорога завершена, отключаем режим строительства дороги
        if isRoadCompleted {
            isBuildingRoad = false
            selectedRoadType = nil
        }
    }
    
    // Поиск непрерывного пути дороги от верха до низа
    private func findContinuousRoadPath() -> [(row: Int, column: Int)]? {
        // Ищем стартовые точки в верхней строке
        for column in 0..<columns {
            if case .road = cells[0][column].content {
                // Пробуем построить путь от этой точки
                var path: [(row: Int, column: Int)] = []
                if findPathRecursive(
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
        currentRow: Int,
        currentColumn: Int,
        path: inout [(row: Int, column: Int)],
        visited: Set<String>
    ) -> Bool {
        // Проверяем границы
        guard currentRow >= 0 && currentRow < rows &&
              currentColumn >= 0 && currentColumn < columns else {
            return false
        }
        
        // Проверяем что это дорога
        guard case .road = cells[currentRow][currentColumn].content else {
            return false
        }
        
        // Создаем ключ для visited
        let key = "\(currentRow)-\(currentColumn)"
        guard !visited.contains(key) else {
            return false
        }
        
        // Добавляем текущую позицию в путь
        path.append((row: currentRow, column: currentColumn))
        var newVisited = visited
        newVisited.insert(key)
        
        // Если достигли последней строки - путь найден
        if currentRow == rows - 1 {
            return true
        }
        
        // Проверяем соседние клетки (вниз, влево, вправо)
        let directions = [(1, 0), (0, -1), (0, 1)] // вниз, влево, вправо
        
        for (rowOffset, colOffset) in directions {
            let newRow = currentRow + rowOffset
            let newColumn = currentColumn + colOffset
            
            if findPathRecursive(
                currentRow: newRow,
                currentColumn: newColumn,
                path: &path,
                visited: newVisited
            ) {
                return true
            }
        }
        
        // Убираем текущую позицию из пути (backtrack)
        path.removeLast()
        return false
    }
    
    // Начать режим апгрейда дороги
    func startRoadUpgrade(at row: Int, column: Int) {
        guard case .road = cells[row][column].content,
              let roadType = cells[row][column].roadType,
              roadType != .asphalt else { return } // Асфальт уже максимальный уровень
        
        isUpgradingRoad = true
        upgradeRoadPosition = (row: row, column: column)
    }
    
    // Отменить режим апгрейда дороги
    func cancelRoadUpgrade() {
        isUpgradingRoad = false
        upgradeRoadPosition = nil
    }
    
    // Апгрейд дороги
    func upgradeRoad(at row: Int, column: Int, gamePoints: inout Int) -> Bool {
        guard row >= 0, row < rows, column >= 0, column < columns,
              case .road = cells[row][column].content,
              let currentRoadType = cells[row][column].roadType else { return false }
        
        let nextRoadType: RoadType
        switch currentRoadType {
        case .sand:
            nextRoadType = .gravel
        case .gravel:
            nextRoadType = .asphalt
        case .asphalt:
            return false // Уже максимальный уровень
        }
        
        let upgradeCost = 20
        guard gamePoints >= upgradeCost else { return false }
        
        gamePoints -= upgradeCost
        
        // Обновляем содержимое клетки с новым типом дороги
        if case .road(_, let isVertical) = cells[row][column].content {
            cells[row][column].content = .road(type: nextRoadType, isVertical: isVertical)
        }
        cells[row][column].roadType = nextRoadType
        
        cancelRoadUpgrade()
        return true
    }
    
    // Для поиска путей для машинок
    func getRoadCells() -> [GameCell] {
        return cells.flatMap { $0 }.filter {
            if case .road = $0.content { return true }
            return false
        }
    }
    
    // Получить соседние дорожные клетки
    func getConnectedRoads(from cell: GameCell) -> [GameCell] {
        let directions = [(-1,0), (1,0), (0,-1), (0,1)] // верх, низ, лево, право
        
        return directions.compactMap { (dRow, dCol) in
            let newRow = cell.row + dRow
            let newCol = cell.column + dCol
            
            guard newRow >= 0,
                  newRow < rows,
                  newCol >= 0,
                  newCol < columns else { return nil }
            
            let neighbor = cells[newRow][newCol]
            if case .road = neighbor.content {
                return neighbor
            }
            return nil
        }
    }
}

class Arrays {
    
    static var levelsDataArray: [LevelsData] = [
        LevelsData(capital: 250, time: 300, goal: 500),
        LevelsData(capital: 350, time: 300, goal: 800),
        LevelsData(capital: 450, time: 300, goal: 1200),
        LevelsData(capital: 500, time: 400, goal: 1200),
        LevelsData(capital: 500, time: 400, goal: 1500),
        LevelsData(capital: 500, time: 400, goal: 2000),
        LevelsData(capital: 650, time: 500, goal: 3000),
        LevelsData(capital: 800, time: 500, goal: 5000),
        LevelsData(capital: 1000, time: 500, goal: 10000),
    ]
    
    static var selectGarage: [Selectable] = [
        Selectable(name: "Garage", image: "house1_1", cost: 100),
        Selectable(name: "Warehouse", image: "house2_1", cost: 250),
        Selectable(name: "Hangar", image: "house3_1", cost: 500),
    ]
    
    static var selectRoad: [Selectable] = [
        Selectable(name: "Sand", image: "selectRoad_1", cost: 10, subText: "Percentage of cargo loss 5%"),
        Selectable(name: "Gravel", image: "selectRoad_2", cost: 30, subText: "Percentage of cargo loss 2%"),
        Selectable(name: "Asphalt", image: "selectRoad_3", cost: 80, subText: "Percentage of cargo loss 0%"),
    ]
}
