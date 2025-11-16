//
//  StatisticsView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 统计分析视图
struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    @EnvironmentObject var dataService: DataService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 标题
                    VStack(spacing: 8) {
                        Text("📊")
                            .font(.system(size: 50))
                        
                        Text("数据统计")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("了解你的心情变化")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 16)
                    
                    // 总览卡片
                    OverviewCard(
                        totalRecords: viewModel.totalRecords,
                        currentStreak: viewModel.currentStreak
                    )
                    .padding(.horizontal)
                    
                    // 本周统计
                    WeeklyStatsCard(
                        stats: viewModel.weeklyStats,
                        average: viewModel.weeklyAverage,
                        trend: viewModel.weeklyTrend
                    )
                    .padding(.horizontal)
                    
                    // 本月趋势
                    MonthlyTrendCard(
                        weeklyAverages: viewModel.getMonthlyWeeklyAverages(),
                        average: viewModel.monthlyAverage
                    )
                    .padding(.horizontal)
                    
                    // 成就
                    AchievementsCard(
                        achievements: dataService.achievements,
                        streak: viewModel.currentStreak,
                        totalRecords: viewModel.totalRecords
                    )
                    .padding(.horizontal)
                    
                    // 底部空白
                    Spacer(minLength: 20)
                }
            }
            .navigationTitle("统计")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// 总览卡片
struct OverviewCard: View {
    let totalRecords: Int
    let currentStreak: Int
    
    var body: some View {
        HStack(spacing: 16) {
            OverviewItem(
                icon: "calendar",
                value: "\(totalRecords)",
                label: "总记录",
                color: .blue
            )
            
            Divider()
            
            OverviewItem(
                icon: "flame.fill",
                value: "\(currentStreak)",
                label: "连续天数",
                color: .orange
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.blue.opacity(0.1),
                            Color.purple.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }
}

/// 总览项
struct OverviewItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(color)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StatisticsView()
        .environmentObject(DataService.shared)
}

