//
//  RecipesFeedEndpoint.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Foundation

// MARK: - RecipesFeedEndpoint

/// All feed-related API endpoints
enum RecipesFeedEndpoint {
    case feed(count: Int)
    case feedPage(count: Int, after: String)
}

// MARK: - EndpointType

extension RecipesFeedEndpoint: EndpointType {
    var baseURL: URL {
        var components = URLComponents()
        components.scheme = Endpoint.RecipesFeedConfiguration.kScheme
        components.host = Endpoint.RecipesFeedConfiguration.kServerURL
        components.path = "\(Endpoint.RecipesFeedConfiguration.kVersion)" + path
        components.queryItems = query.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }

        guard let url = components.url else {
            preconditionFailure("Invalid URL components: \(components)")
        }

        return url
    }

    var query: [String : String] {
        [:]
    }
    
    var path: String {
        switch self {
        case .feed, .feedPage: "/feed"
        }
    }

    var method: HTTPMethod {
        .get
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .feed(let count): [URLQueryItem(name: "limit", value: "\(count)")]
        case .feedPage(let count, let after):
            [
                URLQueryItem(name: "limit", value: "\(count)"),
                URLQueryItem(name: "after", value: after)
            ]
        }
    }

    var headers: [String: String]? {
        nil
    }

    var body: Data? {
        nil
    }
}
