//
//  Achievement.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation

/// 成就模型
struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    // MARK: - Predefined Achievements
    
    /// 所有预定义成就
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "streak_7",
            title: "坚持一周",
            description: "连续记录7天",
            icon: "🏆",
            isUnlocked: false
        ),
        Achievement(
            id: "streak_30",
            title: "坚持一月",
            description: "连续记录30天",
            icon: "🎖️",
            isUnlocked: false
        ),
        Achievement(
            id: "total_100",
            title: "百日记录",
            description: "累计记录100天",
            icon: "⭐",
            isUnlocked: false
        ),
        Achievement(
            id: "happy_week",
            title: "快乐一周",
            description: "连续7天好心情",
            icon: "🌟",
            isUnlocked: false
        )
    ]
}

