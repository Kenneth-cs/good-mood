//
//  StatisticsViewModel.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation
import Combine

/// 统计分析视图模型
class StatisticsViewModel: ObservableObject {
    @Published var weeklyStats: [MoodLevel: Int] = [:]
    @Published var monthlyStats: [MoodLevel: Int] = [:]
    @Published var weeklyAverage: Double = 0
    @Published var monthlyAverage: Double = 0
    @Published var currentStreak: Int = 0
    @Published var totalRecords: Int = 0
    @Published var weeklyTrend: String = ""
    
    private let dataService: DataService
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataService = .shared) {
        self.dataService = dataService
        
        // 监听数据变化
        dataService.$records
            .sink { [weak self] _ in
                self?.calculateStatistics()
            }
            .store(in: &cancellables)
        
        calculateStatistics()
    }
    
    // MARK: - Statistics Calculation
    
    /// 计算所有统计数据
    func calculateStatistics() {
        calculateWeeklyStats()
        calculateMonthlyStats()
        calculateStreak()
        calculateTrend()
        totalRecords = dataService.records.count
    }
    
    /// 计算本周统计
    private func calculateWeeklyStats() {
        let weekRecords = dataService.getWeekRecords()
        weeklyStats = calculateMoodDistribution(for: weekRecords)
        weeklyAverage = calculateAverage(for: weekRecords)
    }
    
    /// 计算本月统计
    private func calculateMonthlyStats() {
        let monthRecords = dataService.getMonthRecords()
        monthlyStats = calculateMoodDistribution(for: monthRecords)
        monthlyAverage = calculateAverage(for: monthRecords)
    }
    
    /// 计算连续记录天数
    private func calculateStreak() {
        currentStreak = dataService.calculateStreak()
    }
    
    /// 计算心情分布
    private func calculateMoodDistribution(for records: [MoodRecord]) -> [MoodLevel: Int] {
        var distribution: [MoodLevel: Int] = [:]
        
        for record in records {
            distribution[record.moodLevel, default: 0] += 1
        }
        
        return distribution
    }
    
    /// 计算平均心情
    private func calculateAverage(for records: [MoodRecord]) -> Double {
        guard !records.isEmpty else { return 0 }
        let sum = records.reduce(0) { $0 + $1.moodLevel.rawValue }
        return Double(sum) / Double(records.count)
    }
    
    /// 计算趋势（与上周对比）
    private func calculateTrend() {
        let thisWeekAvg = weeklyAverage
        let lastWeekAvg = calculateLastWeekAverage()
        
        if thisWeekAvg > lastWeekAvg {
            weeklyTrend = "上升"
        } else if thisWeekAvg < lastWeekAvg {
            weeklyTrend = "下降"
        } else {
            weeklyTrend = "平稳"
        }
    }
    
    /// 计算上周平均心情
    private func calculateLastWeekAverage() -> Double {
        let calendar = Calendar.current
        let today = Date()
        
        guard let lastWeekStart = calendar.date(byAdding: .day, value: -14, to: today),
              let lastWeekEnd = calendar.date(byAdding: .day, value: -7, to: today) else {
            return 0
        }
        
        let lastWeekRecords = dataService.records.filter { record in
            record.date >= lastWeekStart && record.date < lastWeekEnd
        }
        
        return calculateAverage(for: lastWeekRecords)
    }
    
    // MARK: - Helper Methods
    
    /// 获取心情占比
    func getMoodPercentage(_ level: MoodLevel, in stats: [MoodLevel: Int]) -> Double {
        let total = stats.values.reduce(0, +)
        guard total > 0 else { return 0 }
        let count = stats[level] ?? 0
        return Double(count) / Double(total) * 100
    }
    
    /// 获取最常见的心情
    func getMostFrequentMood(in stats: [MoodLevel: Int]) -> MoodLevel? {
        return stats.max(by: { $0.value < $1.value })?.key
    }
    
    /// 获取本周每天的平均心情
    func getWeeklyDailyAverages() -> [Double] {
        var dailyAverages: [Double] = []
        let calendar = Calendar.current
        
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) else {
                continue
            }
            
            if let record = dataService.getRecord(for: date) {
                dailyAverages.insert(Double(record.moodLevel.rawValue), at: 0)
            } else {
                dailyAverages.insert(0, at: 0)
            }
        }
        
        return dailyAverages
    }
    
    /// 获取本月每周的平均心情
    func getMonthlyWeeklyAverages() -> [Double] {
        var weeklyAverages: [Double] = []
        let calendar = Calendar.current
        
        for weekOffset in (0..<4).reversed() {
            guard let weekStart = calendar.date(byAdding: .day, value: -weekOffset * 7 - 6, to: Date()),
                  let weekEnd = calendar.date(byAdding: .day, value: -weekOffset * 7, to: Date()) else {
                continue
            }
            
            let weekRecords = dataService.records.filter { record in
                record.date >= weekStart && record.date <= weekEnd
            }
            
            weeklyAverages.append(calculateAverage(for: weekRecords))
        }
        
        return weeklyAverages
    }
}

