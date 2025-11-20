//
//  ErroResponse.swift
//  RDA
//
//  Created by Eang Kimlong on 11/20/25.
//


struct ErrorResponse: Codable {
    let errorDate: String
    let success: Bool
    let errors: ErrorDetail
}

struct ErrorDetail: Codable {
    let code: Int
    let type: String
    let errorMessage: String
    let path: String
    let timestamp: String
}
