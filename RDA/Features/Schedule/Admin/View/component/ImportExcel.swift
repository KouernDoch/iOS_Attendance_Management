//
//  ImportFileExcel.swift
//  RDA
//
//  Created by sovanara on 3/11/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ImportFileExcel: View {

    @StateObject var scheduleViewModel : ScheduleViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            Color.clear
            .frame(width: 0, height: 0)
            .fileImporter(
                isPresented: $scheduleViewModel.showFileImporter,
                allowedContentTypes: [
                    UTType(filenameExtension: "xlsx") ?? .spreadsheet
                ],
                allowsMultipleSelection: false
            ) { result in
                scheduleViewModel.handleFileImport(result)
            }

            if scheduleViewModel.isLoading {
                ProgressView("Loading Excel file...")
            }

            if let errorMessage = scheduleViewModel.errorMessage {
                Text("Error Haii: \(errorMessage)")
                    .foregroundColor(.red)
                    .padding()
            }

            if !scheduleViewModel.importedData.isEmpty {
                Text("Imported \(scheduleViewModel.importedData.count) rows")
                    .font(.headline)
                
                List(scheduleViewModel.importedData, id: \.self) { item in
                    Text(item)
                }
            }
        }
        .padding()
    }
}
