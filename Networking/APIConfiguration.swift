//
//  APIConfiguration.swift
//  Project
//
//  Created by umtlab03im02 on 02/02/2026.
//

import Foundation

struct APIConfiguration {
    //static let ipAddress = "10.11.12.217"
    //static let port = "3000"
    
    static var baseURL: String {
        return "https://marilee-stichomythic-sharla.ngrok-free.dev/api/v1"
    }
    
    struct Endpoint {
        static let login = "/auth/login"
        static let register = "/auth/register"
        static let topRoomTypes = "/room-types-top/room-type-rankings"
        static let suggestedRooms = "/recommendations/you-might-like"
        static let allRoomTypes = "/room-types/all"
        static let lockedDates = "/bookings/lock-date"
        static let validateBooking = "/bookings/validate"
        static let checkPaymentStatus = "/bookings/check-payment-status"
        static let bookingHistory = "/bookings/customer-history"
        static let paymentHistory = "/bookings/payment-history"
        static let customerSpending = "/bookings/spending"
        static let localGuides = "/local-guides/all"
        static let uploadAvatar = "/customers/upload-avatar"
        static let updateProfile = "/customers/update-profile"
        
    }
}
    
