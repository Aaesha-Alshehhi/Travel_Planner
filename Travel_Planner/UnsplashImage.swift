//
//  UnsplashImage.swift
//  Travel_Planner
//
//  Created by Lomi on 28/02/2025.
//


struct UnsplashImage: Decodable {
    let imageUrl: String
    
    enum CodingKeys: String, CodingKey {
        case urls
    }
    
    enum UrlsKeys: String, CodingKey {
        case regular
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let urlsContainer = try container.nestedContainer(keyedBy: UrlsKeys.self, forKey: .urls)
        imageUrl = try urlsContainer.decode(String.self, forKey: .regular)
    }
}