//
//  TodayRecordCard.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 今日记录卡片（已记录状态）
struct TodayRecordCard: View {
    let record: MoodRecord
    let onEdit: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // 顶部：心情表情和评级
            HStack(spacing: 16) {
                // 大表情
                Text(record.moodLevel.emoji)
                    .font(.system(size: 60))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.moodLevel.title)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("今日心情")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // 笔记内容（如果有）
            if !record.note.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今日笔记")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(record.note)
                        .font(.body)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                        )
                }
            }
            
            // 修改按钮
            Button(action: onEdit) {
                HStack {
                    Image(systemName: "pencil")
                    Text("修改今日记录")
                }
                .font(.subheadline)
                .foregroundColor(.blue)
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.blue.opacity(0.1))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(record.moodLevel.color.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(record.moodLevel.color.opacity(0.3), lineWidth: 2)
        )
    }
}

#Preview {
    TodayRecordCard(
        record: MoodRecord(
            date: Date(),
            moodLevel: .good,
            note: "今天天气很好，心情也不错！"
        ),
        onEdit: {
            print("Edit tapped")
        }
    )
    .padding()
}

