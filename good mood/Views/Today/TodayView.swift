//
//  TodayView.swift
//  good mood
//
//  Created on 2025-11-16.
//

import SwiftUI

/// 今日记录视图
struct TodayView: View {
    @StateObject private var viewModel = TodayViewModel()
    @EnvironmentObject var dataService: DataService
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 标题区域
                    VStack(spacing: 8) {
                        Text("🌤️")
                            .font(.system(size: 60))
                        
                        Text("今天心情怎么样？")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(currentDateString())
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 32)
                    
                    // 主内容区域
                    if viewModel.todayRecord == nil {
                        // 未记录状态
                        VStack(spacing: 16) {
                            // 心情选择器
                            MoodSelectorView(
                                selectedMood: $viewModel.selectedMood,
                                onSelect: { mood in
                                    viewModel.saveMood(mood)
                                }
                            )
                            
                            // 笔记输入（可选）
                            if viewModel.showNoteInput {
                                NoteInputView(text: $viewModel.noteText)
                                    .padding(.horizontal)
                                    .transition(.move(edge: .top).combined(with: .opacity))
                                    .onChange(of: viewModel.noteText) { oldValue, newValue in
                                        // 如果已有今日记录，实时保存笔记
                                        if viewModel.todayRecord != nil {
                                            viewModel.updateNote()
                                        }
                                    }
                            } else {
                                Button {
                                    withAnimation(.spring(response: 0.3)) {
                                        viewModel.toggleNoteInput()
                                    }
                                } label: {
                                    Label("添加今日笔记（可选）", systemImage: "note.text")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                                .padding(.top, 8)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        // 已记录状态
                        TodayRecordCard(
                            record: viewModel.todayRecord!,
                            onEdit: {
                                withAnimation {
                                    viewModel.startEditing()
                                }
                            }
                        )
                        .padding(.horizontal)
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    // 分隔线
                    Divider()
                        .padding(.vertical)
                    
                    // 本周预览
                    WeekPreviewView()
                        .padding(.horizontal)
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("今日")
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                // 成功提示动画
                if viewModel.showSuccessAnimation {
                    successOverlay
                }
            }
        }
    }
    
    // MARK: - Success Overlay
    
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text("已记录今日心情")
                    .font(.headline)
                    .foregroundColor(.primary) // 改为主色，适配深色模式
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
            )
            .shadow(color: Color.black.opacity(0.2), radius: 20)
        }
        .transition(.scale.combined(with: .opacity))
        .animation(.spring(response: 0.3), value: viewModel.showSuccessAnimation)
    }
    
    // MARK: - Helper Methods
    
    private func currentDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: Date())
    }
}

#Preview {
    TodayView()
        .environmentObject(DataService.shared)
}

