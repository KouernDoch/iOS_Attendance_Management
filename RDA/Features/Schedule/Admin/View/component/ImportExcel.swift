//
//  ImportFileExcel.swift
//  RDA
//
//  Created by sovanara on 3/11/25.
//

import SwiftUI
import UniformTypeIdentifiers
import CoreXLSX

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
                handleFileImport(result)
            }

            if scheduleViewModel.isLoading {
                ProgressView("Loading Excel file...")
            }

            if let errorMessage = scheduleViewModel.errorMessage {
                Text(errorMessage)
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

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let fileURL = urls.first else {
                scheduleViewModel.errorMessage = "No file selected"
                return
            }
            
            scheduleViewModel.isLoading = true
            scheduleViewModel.errorMessage = nil
            scheduleViewModel.importedData.removeAll()
            
            guard fileURL.startAccessingSecurityScopedResource() else {
                scheduleViewModel.errorMessage = "Failed to access file. Please grant permission."
                scheduleViewModel.isLoading = false
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                defer {
                    fileURL.stopAccessingSecurityScopedResource()
                }
                do {
                    guard fileURL.pathExtension.lowercased() == "xlsx" else {
                        DispatchQueue.main.async {
                            self.scheduleViewModel.errorMessage = "Unsupported file type. Please select a .xlsx file."
                            self.scheduleViewModel.isLoading = false
                        }
                        return
                    }

                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".xlsx")
                    try? FileManager.default.removeItem(at: tempURL)
                    try FileManager.default.copyItem(at: fileURL, to: tempURL)

                    guard let file = XLSXFile(filepath: tempURL.path) else {
                        DispatchQueue.main.async {
                            self.scheduleViewModel.errorMessage = "Failed to open XLSX file. Please ensure it's a valid Excel file."
                            self.scheduleViewModel.isLoading = false
                        }
                        return
                    }

                    let sharedStrings = try? file.parseSharedStrings()

                    var collectedRows: [String] = []

                    for workbook in try file.parseWorkbooks() {
                        for (name, path) in try file.parseWorksheetPathsAndNames(workbook: workbook) {
                            let worksheet = try file.parseWorksheet(at: path)
                            let rows = worksheet.data?.rows ?? []
                            for row in rows {
                                let rowValues = row.cells.compactMap { cell -> String? in
                                    if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                        return s
                                    }
                                    return cell.value
                                }
                                if !rowValues.isEmpty {
                                    collectedRows.append(rowValues.joined(separator: ", "))
                                }
                            }
                            print("Imported worksheet: \(name ?? " ") with \(rows.count) rows")
                        }
                    }

                    DispatchQueue.main.async {
                        self.scheduleViewModel.importedData = collectedRows
                        if collectedRows.isEmpty {
                            self.scheduleViewModel.errorMessage = "No data found in the Excel file"
                        }
                        self.scheduleViewModel.isLoading = false
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.scheduleViewModel.errorMessage = "Error reading Excel file: \(error.localizedDescription)"
                        self.scheduleViewModel.isLoading = false
                    }
                    print("Error reading Excel file: \(error)")
                }
            }
            
        case .failure(let error):
            scheduleViewModel.errorMessage = "Failed to import file: \(error.localizedDescription)"
            scheduleViewModel.isLoading = false
        }
    }
}
