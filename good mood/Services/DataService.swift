//
//  DataService.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation
import Combine

/// 数据服务层 - 负责数据的增删改查和持久化
class DataService: ObservableObject {
    static let shared = DataService()
    
    // MARK: - Published Properties
    @Published var records: [MoodRecord] = []
    @Published var achievements: [Achievement] = []
    
    // MARK: - Private Properties
    private let recordsKey = "mood_records"
    private let achievementsKey = "achievements"
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Initialization
    init() {
        loadRecords()
        loadAchievements()
    }
    
    // MARK: - Records Management
    
    /// 加载所有记录
    func loadRecords() {
        if let data = userDefaults.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([MoodRecord].self, from: data) {
            records = decoded.sorted { $0.date > $1.date }
        }
    }
    
    /// 保存所有记录
    private func saveRecords() {
        if let encoded = try? JSONEncoder().encode(records) {
            userDefaults.set(encoded, forKey: recordsKey)
        }
    }
    
    /// 添加或更新记录
    /// - Parameter record: 要添加的记录
    func addRecord(_ record: MoodRecord) {
        // 检查是否已存在当天记录
        if let existingIndex = records.firstIndex(where: {
            Calendar.current.isDate($0.date, inSameDayAs: record.date)
        }) {
            // 更新现有记录
            var updatedRecord = record
            updatedRecord.updatedAt = Date()
            records[existingIndex] = updatedRecord
        } else {
            // 添加新记录
            records.append(record)
            records.sort { $0.date > $1.date }
        }
        
        saveRecords()
        checkAchievements()
    }
    
    /// 删除记录
    /// - Parameter record: 要删除的记录
    func deleteRecord(_ record: MoodRecord) {
        records.removeAll { $0.id == record.id }
        saveRecords()
    }
    
    /// 更新记录笔记
    /// - Parameters:
    ///   - record: 要更新的记录
    ///   - newNote: 新的笔记内容
    func updateRecordNote(_ record: MoodRecord, newNote: String) {
        if let index = records.firstIndex(where: { $0.id == record.id }) {
            var updatedRecord = records[index]
            updatedRecord.note = newNote
            updatedRecord.updatedAt = Date()
            records[index] = updatedRecord
            saveRecords()
        }
    }
    
    /// 获取今日记录
    /// - Returns: 今日记录，如果没有则返回nil
    func getTodayRecord() -> MoodRecord? {
        return records.first {
            Calendar.current.isDateInToday($0.date)
        }
    }
    
    /// 获取指定日期的记录
    /// - Parameter date: 日期
    /// - Returns: 该日期的记录，如果没有则返回nil
    func getRecord(for date: Date) -> MoodRecord? {
        return records.first {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }
    
    // MARK: - Statistics
    
    /// 计算连续记录天数
    /// - Returns: 连续天数
    func calculateStreak() -> Int {
        var streak = 0
        var currentDate = Date().startOfDay
        
        while true {
            if records.contains(where: {
                Calendar.current.isDate($0.date, inSameDayAs: currentDate)
            }) {
                streak += 1
                currentDate = currentDate.addingDays(-1)
            } else {
                break
            }
        }
        
        return streak
    }
    
    /// 计算连续好心情天数（心情等级≥4）
    /// - Returns: 连续好心情天数
    func calculateHappyStreak() -> Int {
        var streak = 0
        var currentDate = Date().startOfDay
        
        while true {
            if let record = records.first(where: {
                Calendar.current.isDate($0.date, inSameDayAs: currentDate)
            }), record.moodLevel.rawValue >= 4 {
                streak += 1
                currentDate = currentDate.addingDays(-1)
            } else {
                break
            }
        }
        
        return streak
    }
    
    /// 获取本周记录
    /// - Returns: 本周的所有记录
    func getWeekRecords() -> [MoodRecord] {
        let calendar = Calendar.current
        let today = Date()
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            return []
        }
        
        return records.filter { record in
            record.date >= weekStart && record.date <= today
        }
    }
    
    /// 获取本月记录
    /// - Returns: 本月的所有记录
    func getMonthRecords() -> [MoodRecord] {
        let calendar = Calendar.current
        let today = Date()
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: today)) else {
            return []
        }
        
        return records.filter { record in
            record.date >= monthStart && record.date <= today
        }
    }
    
    // MARK: - Achievements Management
    
    /// 加载成就
    private func loadAchievements() {
        if let data = userDefaults.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        } else {
            // 首次加载，使用默认成就
            achievements = Achievement.allAchievements
            saveAchievements()
        }
    }
    
    /// 保存成就
    private func saveAchievements() {
        if let encoded = try? JSONEncoder().encode(achievements) {
            userDefaults.set(encoded, forKey: achievementsKey)
        }
    }
    
    /// 检查并解锁成就
    private func checkAchievements() {
        var updated = false
        
        // 检查连续7天
        let streak = calculateStreak()
        if streak >= 7 {
            updated = unlockAchievement(id: "streak_7") || updated
        }
        
        // 检查连续30天
        if streak >= 30 {
            updated = unlockAchievement(id: "streak_30") || updated
        }
        
        // 检查总记录100天
        if records.count >= 100 {
            updated = unlockAchievement(id: "total_100") || updated
        }
        
        // 检查连续7天好心情
        let happyStreak = calculateHappyStreak()
        if happyStreak >= 7 {
            updated = unlockAchievement(id: "happy_week") || updated
        }
        
        if updated {
            saveAchievements()
        }
    }
    
    /// 解锁成就
    /// - Parameter id: 成就ID
    /// - Returns: 是否成功解锁（之前未解锁）
    @discardableResult
    private func unlockAchievement(id: String) -> Bool {
        if let index = achievements.firstIndex(where: { $0.id == id }),
           !achievements[index].isUnlocked {
            achievements[index].isUnlocked = true
            achievements[index].unlockedDate = Date()
            return true
        }
        return false
    }
    
    // MARK: - Data Management
    
    /// 清空所有数据
    func clearAllData() {
        records.removeAll()
        achievements = Achievement.allAchievements
        saveRecords()
        saveAchievements()
        
        // 清除UserDefaults中的数据
        userDefaults.removeObject(forKey: recordsKey)
        userDefaults.removeObject(forKey: achievementsKey)
    }
    
    /// 导出数据为JSON
    /// - Returns: JSON字符串
    func exportDataAsJSON() -> String? {
        let exportData: [String: Any] = [
            "records": records.map { record in
                [
                    "date": ISO8601DateFormatter().string(from: record.date),
                    "moodLevel": record.moodLevel.rawValue,
                    "emoji": record.moodLevel.emoji,
                    "note": record.note
                ]
            },
            "exportDate": ISO8601DateFormatter().string(from: Date()),
            "totalRecords": records.count
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        
        return nil
    }
}

