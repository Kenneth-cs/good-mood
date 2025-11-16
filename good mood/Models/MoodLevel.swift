//
//  MoodLevel.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情等级枚举（5级评分）
enum MoodLevel: Int, Codable, CaseIterable, Identifiable {
    case terrible = 1   // 很糟糕
    case bad = 2        // 不太好
    case neutral = 3    // 一般
    case good = 4       // 不错
    case excellent = 5  // 超棒
    
    var id: Int { rawValue }
    
    /// 表情符号
    var emoji: String {
        switch self {
        case .terrible: return "😭"
        case .bad: return "😟"
        case .neutral: return "😐"
        case .good: return "😊"
        case .excellent: return "🤩"
        }
    }
    
    /// 文字描述
    var title: String {
        switch self {
        case .terrible: return "很糟糕"
        case .bad: return "不太好"
        case .neutral: return "一般"
        case .good: return "不错"
        case .excellent: return "超棒"
        }
    }
    
    /// 颜色映射
    var color: Color {
        switch self {
        case .terrible: return Color(hex: "#4A5899")  // 深蓝色
        case .bad: return Color(hex: "#7EA3CC")       // 浅蓝色
        case .neutral: return Color(hex: "#FFD93D")   // 黄色
        case .good: return Color(hex: "#A8E6CF")      // 浅绿色
        case .excellent: return Color(hex: "#FF6B9D") // 粉红色
        }
    }
    
    /// 用于统计的分数
    var score: Double {
        return Double(self.rawValue)
    }
    
    /// 简短描述（兼容旧代码）
    var description: String {
        return title
    }
}

// MARK: - Int Extension for CGFloat

extension Int {
    var cgFloat: CGFloat {
        return CGFloat(self)
    }
}

