

import Foundation

func formatDateTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "h : mm a"
    return formatter.string(from: date)
}

func formatDateInCard(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMM dd, yyyy"
    return formatter.string(from: date)
}

func toDate(_ dateString: String) -> String {
    let inputFormatter = DateFormatter()
    inputFormatter.dateFormat = "dd-MM-yyyy"
    
    let outputFormatter = DateFormatter()
    outputFormatter.dateFormat = "MMM dd, yyyy"
    
    if let date = inputFormatter.date(from: dateString){
        return outputFormatter.string(from: date)
    }else{
        return dateString
    }
}

extension Calendar {
    func daysInMonth(for date: Date) -> Int {
        return range(of: .day, in: .month, for: date)?.count ?? 30
    }
}
