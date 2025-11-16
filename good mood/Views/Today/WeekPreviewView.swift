//
//  WeekPreviewView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 本周心情预览视图
struct WeekPreviewView: View {
    @EnvironmentObject var dataService: DataService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📅 本周心情")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                ForEach(getLast7Days(), id: \.self) { date in
                    VStack(spacing: 6) {
                        // 星期几
                        Text(weekdayName(for: date))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        // 心情表情或占位符
                        if let record = dataService.getRecord(for: date) {
                            Text(record.moodLevel.emoji)
                                .font(.title3)
                        } else {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Text("?")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                )
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
    
    /// 获取最近7天的日期
    private func getLast7Days() -> [Date] {
        return DateHelper.getLastNDays(7)
    }
    
    /// 获取星期几的简称
    private func weekdayName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        formatter.locale = Locale(identifier: "zh_CN")
        let fullName = formatter.string(from: date)
        // 将"周一"转为"一"
        return fullName.replacingOccurrences(of: "周", with: "")
    }
}

#Preview {
    WeekPreviewView()
        .environmentObject(DataService.shared)
        .padding()
}

