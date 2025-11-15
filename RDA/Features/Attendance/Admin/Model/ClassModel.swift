//
//  ClassModel.swift
//  RDA
//
//  Created by sovanara  on 15/11/25.
//

//
//  ClassDepartmentModel.swift
//  RDA
//

import Foundation

struct ClassItem: Identifiable, Hashable {
    let id: String
    let name: String
}

struct DepartmentItem: Identifiable, Hashable {
    let id: String
    let name: String
}

// Static data - Replace these with your actual class IDs from your backend
struct ClassData {
    static let classes: [ClassItem] = [
        ClassItem(id: "1dde10e7-bd65-4f43-891c-25319e086abc", name: "Class PVH"),
        ClassItem(id: "your-class-sr-id-here", name: "Class SR"),
        ClassItem(id: "your-class-kps-id-here", name: "Class KPS"),
        ClassItem(id: "your-class-pp-id-here", name: "Class PP")
    ]
    
    static let departments: [DepartmentItem] = [
        DepartmentItem(id: "it-instructor-id", name: "IT Instructor"),
        DepartmentItem(id: "admin-department-id", name: "Administration"),
        DepartmentItem(id: "hr-department-id", name: "Human Resources")
    ]
}
