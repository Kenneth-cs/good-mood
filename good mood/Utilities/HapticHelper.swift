//
//  HapticHelper.swift
//  good mood
//
//  Created on 2025-11-16.
//

import UIKit

/// 触觉反馈工具类
class HapticHelper {
    /// 产生冲击反馈
    /// - Parameter style: 反馈强度样式
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    /// 产生通知反馈
    /// - Parameter type: 通知类型
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    /// 产生选择反馈
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

