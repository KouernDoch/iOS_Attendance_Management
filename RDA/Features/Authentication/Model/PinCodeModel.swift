
//
//  PinCodeModel.swift
//  RDA
//
//  Created by sovanara  on 3/11/25.
//

import Foundation

//class PinCodeModel: Identifiable, Codable{
//    var id : UUID?
//    var pinCode: String?
//}
//
struct VerifyPINCodeRequest: Codable {
    let pin: String?
}
struct PINCodeRequest: Codable {
    let pin, confirmPin: String?
}

struct PINCodeResponse: Codable {
    let message, status, requestedTime: String?
}
