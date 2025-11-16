//
//  DateHelper.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation

/// 日期处理工具类
class DateHelper {
    /// 获取日期范围内的所有日期数组
    /// - Parameters:
    ///   - startDate: 起始日期
    ///   - endDate: 结束日期
    /// - Returns: 日期数组
    static func getDaysArray(from startDate: Date, to endDate: Date) -> [Date] {
        var dates: [Date] = []
        var currentDate = startDate.startOfDay
        let end = endDate.startOfDay
        
        while currentDate <= end {
            dates.append(currentDate)
            guard let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        
        return dates
    }
    
    /// 获取最近N天的日期数组（倒序，今天在最后）
    /// - Parameter days: 天数
    /// - Returns: 日期数组
    static func getLastNDays(_ days: Int) -> [Date] {
        var dates: [Date] = []
        let today = Date().startOfDay
        
        for i in (0..<days).reversed() {
            if let date = Calendar.current.date(byAdding: .day, value: -i, to: today) {
                dates.append(date)
            }
        }
        
        return dates
    }
    
    /// 判断两个日期是否在同一天
    /// - Parameters:
    ///   - date1: 日期1
    ///   - date2: 日期2
    /// - Returns: 是否同一天
    static func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        return Calendar.current.isDate(date1, inSameDayAs: date2)
    }
}

