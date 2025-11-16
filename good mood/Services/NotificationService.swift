//
//  NotificationService.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation
import UserNotifications

/// 通知服务 - 管理本地通知
class NotificationService {
    static let shared = NotificationService()
    
    private let notificationCenter = UNUserNotificationCenter.current()
    private let dailyReminderIdentifier = "daily_mood_reminder"
    
    private init() {}
    
    // MARK: - Authorization
    
    /// 请求通知权限
    /// - Parameter completion: 完成回调，返回是否授权
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("通知权限请求失败: \(error.localizedDescription)")
                    completion(false)
                } else {
                    completion(granted)
                }
            }
        }
    }
    
    /// 检查通知权限状态
    /// - Parameter completion: 完成回调，返回权限状态
    func checkAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        notificationCenter.getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }
    
    // MARK: - Daily Reminder
    
    /// 设置每日提醒
    /// - Parameter date: 提醒时间（只使用时和分）
    func scheduleDailyReminder(at date: Date) {
        // 先取消已有的提醒
        cancelDailyReminder()
        
        // 创建通知内容
        let content = UNMutableNotificationContent()
        content.title = "记录今天的心情 🌸"
        content.body = "每天记录，发现生活的美好"
        content.sound = .default
        content.badge = 1
        
        // 创建时间触发器（每天固定时间）
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        // 创建通知请求
        let request = UNNotificationRequest(
            identifier: dailyReminderIdentifier,
            content: content,
            trigger: trigger
        )
        
        // 添加通知
        notificationCenter.add(request) { error in
            if let error = error {
                print("添加每日提醒失败: \(error.localizedDescription)")
            } else {
                print("每日提醒已设置: \(components.hour ?? 0):\(components.minute ?? 0)")
            }
        }
    }
    
    /// 取消每日提醒
    func cancelDailyReminder() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [dailyReminderIdentifier])
        print("每日提醒已取消")
    }
    
    /// 检查是否已设置每日提醒
    /// - Parameter completion: 完成回调，返回是否已设置
    func hasScheduledDailyReminder(completion: @escaping (Bool) -> Void) {
        notificationCenter.getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                let hasReminder = requests.contains { $0.identifier == self.dailyReminderIdentifier }
                completion(hasReminder)
            }
        }
    }
    
    // MARK: - Badge
    
    /// 清除角标
    func clearBadge() {
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().setBadgeCount(0)
        }
    }
    
    /// 设置角标数字
    /// - Parameter count: 角标数字
    func setBadge(count: Int) {
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().setBadgeCount(count)
        }
    }
    
    // MARK: - Test Notification
    
    /// 发送测试通知（5秒后触发）
    func sendTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "测试通知 ✅"
        content.body = "通知功能正常工作！"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "test_notification",
            content: content,
            trigger: trigger
        )
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("测试通知失败: \(error.localizedDescription)")
            } else {
                print("测试通知已发送，5秒后显示")
            }
        }
    }
    
    // MARK: - Remove All
    
    /// 移除所有待处理的通知
    func removeAllPendingNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        print("已移除所有待处理通知")
    }
    
    /// 移除所有已送达的通知
    func removeAllDeliveredNotifications() {
        notificationCenter.removeAllDeliveredNotifications()
        clearBadge()
        print("已移除所有已送达通知")
    }
}

