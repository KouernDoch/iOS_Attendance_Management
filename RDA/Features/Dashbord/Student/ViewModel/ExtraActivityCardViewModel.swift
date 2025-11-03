

import Foundation

class ExtraActivityCardViewModel: ObservableObject{
    
    @Published var extraActivitiesList: [ExtraActivity] = []
    
    init () {
        data()
    }
    
    func data(){
        extraActivitiesList = [
            ExtraActivity(date: "Oct 23, 2025", instructorName: "Cher Doch", attendee: 9, overtimeType: "Weekend"),
            ExtraActivity(date: "Oct 23, 2025", instructorName: "Cher Doch", attendee: 9, overtimeType: "Weekend"),
            ExtraActivity(date: "Oct 22, 2025", instructorName: "Cher Seyha", attendee: 9, overtimeType: "Weekend")
        ]
    }
}
