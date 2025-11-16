//
//  RecordDetailSheet.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 心情记录详情弹窗
struct RecordDetailSheet: View {
    let record: MoodRecord
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataService: DataService
    @State private var isEditing = false
    @State private var editedNote: String = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 心情表情（大）
                    Text(record.moodLevel.emoji)
                        .font(.system(size: 100))
                        .padding(.top, 20)
                    
                    // 心情描述
                    VStack(spacing: 8) {
                        Text(record.moodLevel.title)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("心情等级：\(record.moodLevel.rawValue)/5")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                        .padding(.vertical, 8)
                    
                    // 日期信息
                    VStack(alignment: .leading, spacing: 12) {
                        InfoRow(
                            icon: "calendar",
                            label: "日期",
                            value: record.dateString
                        )
                        
                        InfoRow(
                            icon: "clock",
                            label: "星期",
                            value: record.weekdayString
                        )
                        
                        if record.date.isToday {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text("今天")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                    
                    // 笔记内容
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("笔记", systemImage: "note.text")
                                .font(.headline)
                            
                            Spacer()
                            
                            if !record.note.isEmpty && record.date.isToday {
                                Button(isEditing ? "完成" : "编辑") {
                                    if isEditing {
                                        // 保存编辑
                                        dataService.updateRecordNote(record, newNote: editedNote)
                                        HapticHelper.notification(.success)
                                    } else {
                                        // 开始编辑
                                        editedNote = record.note
                                    }
                                    isEditing.toggle()
                                }
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            }
                        }
                        
                        if record.note.isEmpty {
                            Text("没有添加笔记")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            if isEditing {
                                TextEditor(text: $editedNote)
                                    .frame(minHeight: 100)
                                    .padding(8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color(.systemBackground))
                                    )
                            } else {
                                Text(record.note)
                                    .font(.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(record.moodLevel.color.opacity(0.1))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(record.moodLevel.color.opacity(0.3), lineWidth: 1)
                    )
                    
                    // 元数据
                    VStack(alignment: .leading, spacing: 8) {
                        Text("记录信息")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            MetaDataRow(
                                label: "创建时间",
                                value: formatDateTime(record.createdAt)
                            )
                            
                            if record.updatedAt != record.createdAt {
                                MetaDataRow(
                                    label: "更新时间",
                                    value: formatDateTime(record.updatedAt)
                                )
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray6))
                    )
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle("心情详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}

/// 信息行组件
struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .leading)
            
            Text(value)
                .font(.body)
                .fontWeight(.medium)
            
            Spacer()
        }
    }
}

/// 元数据行组件
struct MetaDataRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .foregroundColor(.primary)
        }
    }
}

#Preview {
    RecordDetailSheet(
        record: MoodRecord(
            date: Date(),
            moodLevel: .good,
            note: "今天天气很好，心情也不错！完成了很多工作，感觉很充实。"
        )
    )
    .environmentObject(DataService.shared)
}

