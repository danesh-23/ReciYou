//
//  EndpointType.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - EndpointType

protocol EndpointType {

    /// constructed base url
    var baseURL: URL { get }

    /// path to endpoint - should start with '/'
    var path: String { get }

    /// http method to use for request
    var method: HTTPMethod { get }

    /// headers
    var headers: HTTPHeaders? { get }

    /// query parameters
    var query: [String: String] { get }

}

// MARK: - Endpoint

enum Endpoint {
    /// Nested enum for endpoint configuration constants.
    enum RecipesListConfiguration {

        static let kScheme = "https"
        static let kVersion = "{versioning-recime-uses}"
        static let kServerURL = "{domain-RecipesList-uses}"
        static let kExpiryPeriod: Double = 60
    }

    enum RecipesFeedConfiguration {
        static let kScheme = "https"
        static let kVersion = "{versioning-recime-uses}"
        static let kServerURL = "{domain-RecipesFeed-uses}"
    }
}
