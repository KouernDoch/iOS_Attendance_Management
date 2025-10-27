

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
