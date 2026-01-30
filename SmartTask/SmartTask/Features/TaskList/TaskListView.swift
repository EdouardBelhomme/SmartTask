//
//  TaskListView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData
import WidgetKit

struct TaskListView: View {
    @Environment(AppState.self) private var appState
    @Environment(AppContainer.self) private var appContainer
    @Environment(\.modelContext) private var modelContext
    @AppStorage("userName") private var userName: String = "Edouard"
    
    @State private var showingAddTask = false
    @State private var showingSettings = false
    @State private var showConfetti = false
    
    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let key: String
        if hour < 12 { key = "greeting_morning" }
        else if hour < 18 { key = "greeting_afternoon" }
        else { key = "greeting_evening" }
        
        let format = NSLocalizedString(key, comment: "")
        return String(format: format, userName)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            Color.offWhite.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // --- HEADER ---
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Date().formatted(date: .complete, time: .omitted).capitalized)
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(.secondary)
                                .padding(.top, 4)
                            
                            Text(greetingText)
                                .font(.system(size: 34, weight: .black, design: .rounded))
                                .foregroundStyle(Color.darkText)
                        }
                        Spacer()
                        Button { showingSettings = true } label: {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(Color.gray.opacity(0.8))
                                .padding(8)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.05), radius: 5)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    VStack(spacing: 16) {
                        FilteredTaskSummary(filter: appState.currentContext == "All" ? nil : appState.currentContext)
                            .padding(.horizontal, 24)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(title: NSLocalizedString("filter_all", comment: ""), icon: "tray.full", isSelected: appState.currentContext == "All") {
                                    withAnimation { appState.currentContext = "All" }
                                }
                                FilterChip(title: NSLocalizedString("category_personal", comment: ""), icon: "person.fill", color: Color.Brand.personal, isSelected: appState.currentContext == "Personal") {
                                    withAnimation { appState.currentContext = "Personal" }
                                }
                                FilterChip(title: NSLocalizedString("category_work", comment: ""), icon: "briefcase.fill", color: Color.Brand.work, isSelected: appState.currentContext == "Work") {
                                    withAnimation { appState.currentContext = "Work" }
                                }
                                FilterChip(title: NSLocalizedString("category_shopping", comment: ""), icon: "cart.fill", color: Color.Brand.shopping, isSelected: appState.currentContext == "Shopping") {
                                    withAnimation { appState.currentContext = "Shopping" }
                                }
                            }
                            .padding(.horizontal, 24) 
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 16)
                .background(Color.offWhite.ignoresSafeArea())
                
                FilteredTaskList(filter: appState.currentContext == "All" ? nil : appState.currentContext, showConfetti: $showConfetti)
            }
            
            // --- MAGIC FAB ---
            Button(action: { showingAddTask = true }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(Color.Brand.primary)
                    .clipShape(Circle())
                    .shadow(color: Color.Brand.primary.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.trailing, 24)
            .padding(.bottom, 30)
            .frame(maxWidth: .infinity, alignment: .trailing)
            
            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showingAddTask) { AddTaskView() }
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .onAppear {
            appContainer.locationManager.requestPermission()
        }
    }
}

// --- SOUS-VUES ---

struct FilteredTaskList: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [TaskItem]
    @Binding var showConfetti: Bool
    
    init(filter: String?, showConfetti: Binding<Bool>) {
        self._showConfetti = showConfetti
        if let category = filter {
            _tasks = Query(filter: #Predicate<TaskItem> { $0.category == category }, sort: \TaskItem.createdAt, order: .reverse)
        } else {
            _tasks = Query(sort: \TaskItem.createdAt, order: .reverse)
        }
    }
    
    var body: some View {
        if tasks.isEmpty {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.Brand.primary.opacity(0.5))
                    .padding()
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.05), radius: 10)
                
                Text(NSLocalizedString("no_tasks_title", comment: ""))
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.darkText)
                
                Text(NSLocalizedString("no_tasks_desc", comment: ""))
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        } else {
            List {
                ForEach(tasks) { task in
                    ZStack {
                        NavigationLink(destination: TaskDetailView(task: task)) {
                            EmptyView()
                        }
                        .opacity(0)
                        
                        TaskCard(task: task) {
                            withAnimation {
                                task.isCompleted.toggle()
                                if task.isCompleted {
                                    showConfetti = true
                                    let generator = UINotificationFeedbackGenerator()
                                    generator.notificationOccurred(.success)
                                    
                                    try? modelContext.save()
                                    WidgetCenter.shared.reloadAllTimelines()
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        showConfetti = false
                                    }
                                } else {
                                    try? modelContext.save()
                                    WidgetCenter.shared.reloadAllTimelines()
                                }
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            modelContext.delete(task)
                            try? modelContext.save()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Label(NSLocalizedString("delete_button", comment: ""), systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            modelContext.delete(task)
                            try? modelContext.save()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Label(NSLocalizedString("delete_button", comment: ""), systemImage: "trash")
                        }
                    }
                }
                
                Color.clear.frame(height: 100)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
            .background(Color.clear)
        }
    }
}

struct FilteredTaskSummary: View {
    @Query private var tasks: [TaskItem]
    
    init(filter: String?) {
        if let category = filter {
            _tasks = Query(filter: #Predicate<TaskItem> { $0.category == category }, sort: \TaskItem.createdAt, order: .reverse)
        } else {
            _tasks = Query(sort: \TaskItem.createdAt, order: .reverse)
        }
    }
    
    var body: some View {
        HStack {
            let count = tasks.filter { !$0.isCompleted }.count
            VStack(alignment: .leading) {
                Text("\(count)")
                    .font(.system(size: 42, weight: .heavy, design: .rounded))
                    .foregroundStyle(activeSummaryColor)
                
                Text(count == 0 ? NSLocalizedString("all_done_summary", comment: "") : NSLocalizedString("tasks_remaining_summary", comment: ""))
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            ZStack {
                Circle().stroke(Color.Brand.personal.opacity(0.2), lineWidth: 8)
                let completed = tasks.filter { $0.isCompleted }.count
                let total = tasks.count
                let progress = total > 0 ? Double(completed) / Double(total) : 0.0
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        Color.Gradients.primary,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.0), value: progress)
            }
            .frame(width: 60, height: 60)
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    
    private var activeSummaryColor: Color {
        Color.Brand.primary
    }
}

#Preview {
    TaskListView()
        .modelContainer(for: TaskItem.self, inMemory: true)
        .environment(AppState.shared)
        .environment(AppContainer.shared)
}