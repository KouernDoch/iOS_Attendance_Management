import SwiftUI

class ScheduleViewModel: ObservableObject{
    @Published var shedules: [ScheduleModel] = [
        ScheduleModel(
            instructorName: "Kim jong un",
            shift: Shift.Morning,
            startTime: "08:00 am",
            endTime: "5:00 pm",
            weekdayType: DayType.Weekday,
            duration: "8:00",
            status: ScheduleStatus.Padding
        ),
        ScheduleModel(
            instructorName: "Cher Doch",
            shift: Shift.Morning,
            startTime: "01:30 pm",
            endTime: "5:00 pm",
            weekdayType: DayType.Weekend,
            duration: "3:30",
            status: ScheduleStatus.Completed
        ),
        ScheduleModel(
            instructorName: "Cher Seyha",
            shift: Shift.Morning,
            startTime: "08:00 am",
            endTime: "12:00 pm",
            weekdayType: DayType.Weekday,
            duration: "4:00",
            status: ScheduleStatus.Assinged
        ),
        ScheduleModel(
            instructorName: "Cher Seyha",
            shift: Shift.Morning,
            startTime: "08:00 am",
            endTime: "12:00 pm",
            weekdayType: DayType.Weekday,
            duration: "4:00",
            status: ScheduleStatus.Assinged
        )
    ]
}
