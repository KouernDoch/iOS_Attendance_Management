//
//  WarningAlertSettingViewModel.swift
//  RDA
//
//  Created by So Chetra on 25/11/25.
//
import Foundation

@MainActor
class WarningAlertSettingViewModel: ObservableObject {
    
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var warningAlertSettingPayload: WarningAlertSettingPayload?
    
    @Published var isCreateSuccess: WarningAlertSettingResponse?
    
    func fetchWarningAlertSetting() async {
        isLoading = true
        defer {isLoading = false}
        do{
            let response = try await WarningAlertSettingService.shared.getWarningAlertSetting()
            if response.status == "OK"{
                self.warningAlertSettingPayload = response.payload
            }else{
                self.errorMessage = response.message
            }
        }catch{
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createWarningAlertSetting(requestBody: WarningAlertSettingRequest) async {
        isLoading = true
        defer {isLoading = false}
        
        self.isCreateSuccess = nil
        do{
            let response = try await WarningAlertSettingService.shared.createWarningAlertSetting(requestBody: requestBody)
            self.isCreateSuccess = response
            if response.status == "OK"{
                print("create warning alert setting successfully")
                self.warningAlertSettingPayload = response.payload
                await fetchWarningAlertSetting()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("can not create warning alert setting")
            self.errorMessage = error.localizedDescription
        }
    }
}
