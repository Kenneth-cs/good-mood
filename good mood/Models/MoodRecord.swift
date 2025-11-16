//
//  MoodRecord.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation

/// 心情记录模型
struct MoodRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date              // 记录日期（年月日）
    let moodLevel: MoodLevel    // 心情等级
    var note: String            // 笔记内容
    let createdAt: Date         // 创建时间戳
    var updatedAt: Date         // 更新时间戳
    
    init(
        id: UUID = UUID(),
        date: Date,
        moodLevel: MoodLevel,
        note: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date.startOfDay // 统一为当天0点
        self.moodLevel = moodLevel
        self.note = note
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // MARK: - Computed Properties
    
    /// 格式化的日期字符串
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    /// 星期几
    var weekdayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    /// 是否有笔记
    var hasNote: Bool {
        return !note.isEmpty
    }
}

