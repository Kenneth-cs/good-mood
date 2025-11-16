//
//  AchievementsCard.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 成就卡片
struct AchievementsCard: View {
    let achievements: [Achievement]
    let streak: Int
    let totalRecords: Int
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack {
                Text("🏆 成就")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(unlockedCount)/\(achievements.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // 进度信息
            VStack(spacing: 12) {
                // 连续记录
                ProgressInfoRow(
                    icon: "flame.fill",
                    label: "连续记录",
                    current: streak,
                    target: 30,
                    unit: "天",
                    color: .orange
                )
                
                // 总记录
                ProgressInfoRow(
                    icon: "star.fill",
                    label: "总记录",
                    current: totalRecords,
                    target: 100,
                    unit: "天",
                    color: .yellow
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
            )
            
            Divider()
            
            // 成就列表
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 12
            ) {
                ForEach(achievements) { achievement in
                    AchievementBadge(achievement: achievement)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

/// 进度信息行
struct ProgressInfoRow: View {
    let icon: String
    let label: String
    let current: Int
    let target: Int
    let unit: String
    let color: Color
    
    var progress: Double {
        min(Double(current) / Double(target), 1.0)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(current)/\(target)\(unit)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(
                            width: geometry.size.width * progress,
                            height: 8
                        )
                }
            }
            .frame(height: 8)
        }
    }
}

/// 成就徽章
struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 12) {
            // 图标
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.yellow.opacity(0.2) : Color(.systemGray5))
                    .frame(width: 60, height: 60)
                
                Text(achievement.icon)
                    .font(.system(size: 30))
                    .grayscale(achievement.isUnlocked ? 0 : 1)
                    .opacity(achievement.isUnlocked ? 1 : 0.5)
            }
            
            // 标题
            Text(achievement.title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(achievement.isUnlocked ? .primary : .secondary)
            
            // 描述
            Text(achievement.description)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // 解锁日期
            if achievement.isUnlocked, let date = achievement.unlockedDate {
                Text(formatDate(date))
                    .font(.caption2)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    achievement.isUnlocked ? Color.yellow.opacity(0.5) : Color.clear,
                    lineWidth: 2
                )
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

#Preview {
    AchievementsCard(
        achievements: [
            Achievement(
                id: "streak_7",
                title: "坚持一周",
                description: "连续记录7天",
                icon: "🏆",
                isUnlocked: true,
                unlockedDate: Date()
            ),
            Achievement(
                id: "streak_30",
                title: "坚持一月",
                description: "连续记录30天",
                icon: "🎖️",
                isUnlocked: false
            )
        ],
        streak: 12,
        totalRecords: 45
    )
    .padding()
}

