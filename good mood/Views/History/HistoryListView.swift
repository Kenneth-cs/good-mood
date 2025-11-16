//
//  HistoryListView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 历史记录列表视图
struct HistoryListView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @EnvironmentObject var dataService: DataService
    @State private var showFilterSheet = false
    @State private var recordToDelete: MoodRecord?
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 搜索栏
                SearchBar(text: $viewModel.searchText)
                    .padding()
                
                // 筛选按钮栏
                if viewModel.hasActiveFilters {
                    ActiveFiltersBar(viewModel: viewModel)
                }
                
                // 记录列表
                if viewModel.displayedRecords.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(viewModel.displayedRecords) { record in
                            HistoryRecordRow(record: record)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    // 可以导航到详情页或显示Sheet
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        recordToDelete = record
                                        showDeleteAlert = true
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("历史记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showFilterSheet = true
                    } label: {
                        Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .foregroundColor(viewModel.hasActiveFilters ? .blue : .primary)
                    }
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheet(viewModel: viewModel)
            }
            .alert("删除记录", isPresented: $showDeleteAlert, presenting: recordToDelete) { record in
                Button("取消", role: .cancel) { }
                Button("删除", role: .destructive) {
                    viewModel.deleteRecord(record)
                    HapticHelper.notification(.success)
                }
            } message: { record in
                Text("确定要删除 \(record.dateString) 的记录吗？")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: viewModel.hasActiveFilters ? "magnifyingglass" : "clock")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))
            
            Text(viewModel.hasActiveFilters ? "没有找到记录" : "还没有历史记录")
                .font(.headline)
            
            Text(viewModel.hasActiveFilters ? "尝试调整筛选条件" : "开始记录你的心情吧")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if viewModel.hasActiveFilters {
                Button("清除筛选") {
                    viewModel.clearAllFilters()
                }
                .padding(.top, 8)
            }
            
            Spacer()
        }
    }
}

/// 搜索栏
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索笔记内容", text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

/// 活动筛选条栏
struct ActiveFiltersBar: View {
    @ObservedObject var viewModel: HistoryViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // 时间范围
                if viewModel.selectedTimeRange != .all {
                    FilterChip(
                        text: viewModel.selectedTimeRange.rawValue,
                        onRemove: {
                            viewModel.selectedTimeRange = .all
                        }
                    )
                }
                
                // 心情筛选
                ForEach(Array(viewModel.selectedMoodFilter), id: \.self) { mood in
                    FilterChip(
                        text: "\(mood.emoji) \(mood.title)",
                        onRemove: {
                            viewModel.toggleMoodFilter(mood)
                        }
                    )
                }
                
                // 清除所有
                if viewModel.hasActiveFilters {
                    Button("清除全部") {
                        viewModel.clearAllFilters()
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            .padding(.horizontal)
        }
        .padding(.bottom, 8)
    }
}

/// 筛选标签
struct FilterChip: View {
    let text: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.caption)
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.caption2)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.blue.opacity(0.1))
        .foregroundColor(.blue)
        .cornerRadius(8)
    }
}

/// 历史记录行
struct HistoryRecordRow: View {
    let record: MoodRecord
    
    var body: some View {
        HStack(spacing: 16) {
            // 心情表情
            Text(record.moodLevel.emoji)
                .font(.system(size: 40))
            
            // 内容
            VStack(alignment: .leading, spacing: 6) {
                // 日期和星期
                HStack {
                    Text(record.dateString)
                        .font(.headline)
                    
                    Text(record.weekdayString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if record.date.isToday {
                        Text("今天")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
                
                // 心情描述
                Text(record.moodLevel.title)
                    .font(.subheadline)
                    .foregroundColor(record.moodLevel.color)
                
                // 笔记预览
                if !record.note.isEmpty {
                    Text(record.note)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // 右箭头
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
}

/// 筛选Sheet
struct FilterSheet: View {
    @ObservedObject var viewModel: HistoryViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List {
                // 时间范围
                Section("时间范围") {
                    ForEach(HistoryViewModel.TimeRange.allCases) { range in
                        Button {
                            viewModel.selectedTimeRange = range
                        } label: {
                            HStack {
                                Text(range.rawValue)
                                    .foregroundColor(.primary)
                                Spacer()
                                if viewModel.selectedTimeRange == range {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
                
                // 心情筛选
                Section("心情类型") {
                    ForEach(MoodLevel.allCases) { mood in
                        Button {
                            viewModel.toggleMoodFilter(mood)
                        } label: {
                            HStack {
                                Text(mood.emoji)
                                Text(mood.title)
                                    .foregroundColor(.primary)
                                Spacer()
                                if viewModel.selectedMoodFilter.contains(mood) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("筛选")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("重置") {
                        viewModel.clearAllFilters()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    HistoryListView()
        .environmentObject(DataService.shared)
}

