//
//  TodayViewModel.swift
//  good mood
//
//  Created on 2025-11-16.
//

import Foundation
import Combine

/// 今日记录页面视图模型
class TodayViewModel: ObservableObject {
    @Published var selectedMood: MoodLevel?
    @Published var noteText: String = ""
    @Published var showNoteInput: Bool = false
    @Published var showSuccessAnimation: Bool = false
    @Published var todayRecord: MoodRecord?
    @Published var isEditing: Bool = false // 是否处于编辑模式
    
    private let dataService: DataService
    private var cancellables = Set<AnyCancellable>()
    
    init(dataService: DataService = .shared) {
        self.dataService = dataService
        loadTodayRecord()
        
        // 监听数据变化（仅在非编辑模式下更新）
        dataService.$records
            .sink { [weak self] _ in
                guard let self = self, !self.isEditing else { return }
                self.loadTodayRecord()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Methods
    
    /// 加载今日记录
    func loadTodayRecord() {
        todayRecord = dataService.getTodayRecord()
        
        if let record = todayRecord {
            selectedMood = record.moodLevel
            noteText = record.note
            showNoteInput = !record.note.isEmpty
        } else {
            selectedMood = nil
            noteText = ""
            showNoteInput = false
        }
    }
    
    /// 保存心情记录
    func saveMood(_ mood: MoodLevel) {
        let record = MoodRecord(
            date: Date(),
            moodLevel: mood,
            note: noteText.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        dataService.addRecord(record)
        
        // 退出编辑模式
        isEditing = false
        
        // 显示成功动画
        showSuccessAnimation = true
        HapticHelper.notification(.success)
        
        // 重新加载今日记录
        loadTodayRecord()
        
        // 2秒后隐藏动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.showSuccessAnimation = false
        }
    }
    
    /// 更新笔记
    func updateNote() {
        guard let record = todayRecord else { return }
        dataService.updateRecordNote(record, newNote: noteText)
    }
    
    /// 切换笔记输入框显示
    func toggleNoteInput() {
        showNoteInput.toggle()
    }
    
    /// 开始编辑（已记录状态）
    func startEditing() {
        // 进入编辑模式
        isEditing = true
        
        // 保存当前记录的数据
        if let record = todayRecord {
            selectedMood = record.moodLevel
            noteText = record.note
            showNoteInput = !record.note.isEmpty
        }
        
        // 清空今日记录，切换到编辑界面
        todayRecord = nil
    }
}

