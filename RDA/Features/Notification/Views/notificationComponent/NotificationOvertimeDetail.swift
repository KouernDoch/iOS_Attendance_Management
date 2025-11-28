//
//  NotificationOvertimeDetail.swift
//  RDA
//
//  Created by MacBook on 11/28/25.
//
import SwiftUI

struct NotificationOvertimeDetail: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Objective"
    var role: String
    var status : Status = .pending
    var briefReasonPlaceholder = "Dear teacher I would to ask for a short break"
    var calendar = Calendar.current
    
    var overtimeId: String = ""
    @ObservedObject var overtimeViewModel: OvertimeRequestViewModel
    @StateObject var alertManager = NativeAlertManager.shared
    var isNotification = false
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack() {
                    VStack(spacing: 20) {
                        CustomToolBarProfile(geometry: geometry, fullname: overtimeViewModel.overtimeDetailPayload?.currentUser?.fullName ?? "Unknown User", studentClass: overtimeViewModel.overtimeDetailPayload?.className ?? "Unknown Class", status: overtimeViewModel.overtimeDetailPayload?.status ?? .pending,imageUrl: overtimeViewModel.overtimeDetailPayload?.currentUser?.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/0e/ca/750ecacc96fb4eeef7aaa03e7d7d3c2f.jpg")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Overtime Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                                .foregroundStyle(.prime)
                                .fontWeight(.semibold)
                            HStack{
                                DateView(label: "Start Time", selectedDate: overtimeViewModel.overtimeDetailPayload?.startedTime ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
                                DateView(label: "End Time", selectedDate: overtimeViewModel.overtimeDetailPayload?.endedTime ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
                            }
                            HStack{
                                DurationLabel(duration: overtimeViewModel.overtimeDetailPayload?.duration.formattedDuration() ?? "--:--:--", isViewOnly: true)
                                DateView(label: "Date", selectedDate: overtimeViewModel.overtimeDetailPayload?.requestTime.formattedDate() ?? "--:--:--", iconUrl: "calendar")
                            }
                            
                            TextEditField(label: reasonType, briefReasonPlaceholder: overtimeViewModel.overtimeDetailPayload?.objective ?? briefReasonPlaceholder, briefReason: .constant(""), isViewOnly: true)
                            
                        }
                        .padding()
                        .padding(.vertical, 10)
                        .background(.whi)
                        .cornerRadius(15)
                        Spacer()
                    }
                    .padding()
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbarBackground(.clear, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.backward")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.black)
                                .padding(8)
                                .background(Color.clear)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Overtime Detail")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                }
            }
            .task {
                await overtimeViewModel.getOvertimeById(overtimeId: overtimeId)
            }
        }
    }
}

#Preview {
    NavigationStack{
        ZStack{
            Color.background.ignoresSafeArea()
            NotificationOvertimeDetail(role: "student", overtimeViewModel: OvertimeRequestViewModel())
                .environmentObject(LanguageManager.shared)
        }
    }
}
