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

struct ClassData {
    static let classes: [ClassItem] = [
        ClassItem(id: "1dde10e7-bd65-4f43-891c-25319e086abc", name: "PVH"),
        ClassItem(id: "65464194-d8da-4a8e-900f-bb24c8131668", name: "PP"),
        ClassItem(id: "6c7647f4-ac10-4a88-bf08-5f9f6fae7bc7", name: "BTB"),
        ClassItem(id: "6c7647f4-ac10-4a88-af08-5f9f6fae7bc7", name: "KPS"),
        ClassItem(id: "6c7647f4-ac10-4a88-cf08-5f9f6fae7bc7", name: "SR")
    ]
    
    static let departments: [DepartmentItem] = [
        DepartmentItem(id: "it-instructor-id", name: "IT Instructor"),
    ]
}
