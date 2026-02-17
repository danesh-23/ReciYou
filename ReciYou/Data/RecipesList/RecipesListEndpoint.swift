//
//  RecipesListEndpoint.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - RecipesListEndpoint

enum RecipesListEndpoint {
    case recipesList
}

// MARK: EndpointType

extension RecipesListEndpoint: EndpointType {
    var baseURL: URL {
        var components = URLComponents()
        components.scheme = Endpoint.RecipesListConfiguration.kScheme
        components.host = Endpoint.RecipesListConfiguration.kServerURL
        components.path = "\(Endpoint.RecipesListConfiguration.kVersion)" + path
        components.queryItems = query.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }

        guard let url = components.url else {
            preconditionFailure("Invalid URL components: \(components)")
        }

        return url
    }

    var path: String {
        switch self {
        case .recipesList: "{endpoint-name}"
        }
    }

    var query: [String: String] {
        switch self {
        case .recipesList:
            [
                "query-key": "value" // could potentially be user_id or initial limit
            ]
        }
    }

    var method: HTTPMethod {
        switch self {
        case .recipesList: .get
        }
    }

    var headers: HTTPHeaders? {
        switch self {
        case .recipesList:
            [
                "header-key": "value" // ex: "x-app-id" / "x-app-key" etc.
            ]
        }
    }
}
