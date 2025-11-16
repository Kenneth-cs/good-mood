//
//  Date+Extension.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation

extension Date {
    /// 获取当天0点时刻
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// 获取周几（1=周日, 2=周一, ..., 7=周六）
    var weekday: Int {
        return Calendar.current.component(.weekday, from: self)
    }
    
    /// 获取年份
    var year: Int {
        return Calendar.current.component(.year, from: self)
    }
    
    /// 获取月份
    var month: Int {
        return Calendar.current.component(.month, from: self)
    }
    
    /// 获取日期
    var day: Int {
        return Calendar.current.component(.day, from: self)
    }
    
    /// 格式化显示日期
    /// - Parameter style: 日期格式样式
    /// - Returns: 格式化后的字符串
    func formatted(style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: self)
    }
    
    /// 判断是否是今天
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// 判断是否在同一天
    /// - Parameter date: 要比较的日期
    /// - Returns: 是否同一天
    func isSameDay(as date: Date) -> Bool {
        return Calendar.current.isDate(self, inSameDayAs: date)
    }
    
    /// 添加天数
    /// - Parameter days: 要添加的天数
    /// - Returns: 新的日期
    func addingDays(_ days: Int) -> Date {
        return Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
}

