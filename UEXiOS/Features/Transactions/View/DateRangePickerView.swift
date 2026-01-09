//
//  DateRangePickerView.swift
//  UEXiOS
//
//  Created by Auto on 06.01.2026.
//

import SwiftUI

struct DateRangePickerView: View {
    @Binding var isPresented: Bool
    @Binding var dateFrom: Date?
    @Binding var dateTo: Date?
    
    @State private var currentMonth: Date = Date()
    @State private var selectedDateFrom: Date?
    @State private var selectedDateTo: Date?
    
    var onApply: () -> Void
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    var body: some View {
        ZStack {
            // Blur background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                }
            
            // Centered content
            VStack(spacing: 0) {
                // "Date range" label above calendar
                Text("Date range")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                
                // Calendar container
                VStack(spacing: 16) {
                    // Navigation header with month/year
                    HStack {
                        // Previous month button
                        Button {
                            withAnimation {
                                currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                            }
                        } label: {
                            Text("<")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                                .frame(width: 30, height: 30)
                        }
                        
                        Spacer()
                        
                        // Month/Year pill
                        Text(dateFormatter.string(from: currentMonth))
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color(hex: "#00408A").opacity(0.3))
                            .clipShape(Capsule())
                        
                        Spacer()
                        
                        // Next month button
                        Button {
                            withAnimation {
                                currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                            }
                        } label: {
                            Text(">")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)
                                .frame(width: 30, height: 30)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Days of week header
                    HStack(spacing: 0) {
                        ForEach(["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], id: \.self) { day in
                            Text(day)
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.tertiaryText)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Calendar grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                        ForEach(daysInMonth, id: \.self) { date in
                            if let date = date {
                                DayView(
                                    date: date,
                                    isCurrentMonth: calendar.isDate(date, equalTo: currentMonth, toGranularity: .month),
                                    isSelectedFrom: selectedDateFrom != nil && calendar.isDate(date, inSameDayAs: selectedDateFrom!),
                                    isSelectedTo: selectedDateTo != nil && calendar.isDate(date, inSameDayAs: selectedDateTo!),
                                    isInRange: isDateInRange(date)
                                ) {
                                    handleDateSelection(date)
                                }
                            } else {
                                Text("")
                                    .frame(height: 32)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Action buttons
                    HStack(spacing: 12) {
                        Button {
                            isPresented = false
                        } label: {
                            Text("Cancel")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        
                        Button {
                            dateFrom = selectedDateFrom
                            dateTo = selectedDateTo != nil ? calendarEndOfDay(selectedDateTo!) : nil
                            onApply()
                            isPresented = false
                        } label: {
                            Text("Apply")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(.primaryBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .disabled(selectedDateFrom == nil || selectedDateTo == nil || selectedDateTo! < selectedDateFrom!)
                        .opacity((selectedDateFrom == nil || selectedDateTo == nil || selectedDateTo! < selectedDateFrom!) ? 0.5 : 1.0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
                .padding(.vertical, 16)
                .background(.primaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(.white.opacity(0.1), lineWidth: 1)
                )
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: 400)
        }
        .onAppear {
            selectedDateFrom = dateFrom
            selectedDateTo = dateTo
            if let from = dateFrom {
                currentMonth = from
            }
        }
    }
    
    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let firstDayOfMonth = calendar.dateInterval(of: .month, for: currentMonth)?.start else {
            return []
        }
        
        // Get first day of week for the first day of month
        let firstDayWeekday = calendar.component(.weekday, from: firstDayOfMonth) - 1 // 0 = Sunday
        
        // Get number of days in month
        let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 0
        
        var days: [Date?] = []
        
        // Add empty cells for days before month starts
        for _ in 0..<firstDayWeekday {
            days.append(nil)
        }
        
        // Add days of the month
        for day in 1...daysInMonth {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    private func handleDateSelection(_ date: Date) {
        if selectedDateFrom == nil {
            // First selection - set as "from" date
            selectedDateFrom = date
            selectedDateTo = nil
        } else if selectedDateTo == nil {
            // Second selection - set as "to" date
            if date < selectedDateFrom! {
                // If selected date is before "from", swap them
                selectedDateTo = selectedDateFrom
                selectedDateFrom = date
            } else {
                selectedDateTo = date
            }
        } else {
            // Reset and start new selection
            selectedDateFrom = date
            selectedDateTo = nil
        }
    }
    
    private func isDateInRange(_ date: Date) -> Bool {
        guard let from = selectedDateFrom, let to = selectedDateTo else { return false }
        return date >= calendar.startOfDay(for: from) && date <= calendar.startOfDay(for: to)
    }
    
    private func calendarEndOfDay(_ date: Date) -> Date {
        return calendar.date(bySettingHour: 23, minute: 59, second: 59, of: date) ?? date
    }
}

struct DayView: View {
    let date: Date
    let isCurrentMonth: Bool
    let isSelectedFrom: Bool
    let isSelectedTo: Bool
    let isInRange: Bool
    let onTap: () -> Void
    
    private let calendar = Calendar.current
    
    private var dayNumber: Int {
        calendar.component(.day, from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            Text("\(dayNumber)")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(
                    isSelectedFrom || isSelectedTo ? .white :
                    isCurrentMonth ? .primaryText : .tertiaryText
                )
                .frame(width: 32, height: 32)
                .background(
                    Group {
                        if isSelectedFrom || isSelectedTo {
                            Color.primaryBlue
                        } else if isInRange {
                            Color.primaryBlue.opacity(0.3)
                        } else {
                            Color.clear
                        }
                    }
                )
                .clipShape(Circle())
        }
    }
}

#Preview {
    DateRangePickerView(
        isPresented: .constant(true),
        dateFrom: .constant(nil),
        dateTo: .constant(nil),
        onApply: {}
    )
}
