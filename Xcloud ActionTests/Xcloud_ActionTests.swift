//
//  Xcloud_ActionTests.swift
//  Xcloud ActionTests
//
//  Created by Stephan Tomforde on 14.09.23.
//

import XCTest
@testable import Xcloud_Action


final class Xcloud_ActionTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    /// Mehr als eine Seite: früher fehlte alles nach den ersten 30 Repos.
    func testFetchProjectsOfAccountLoadsAllPages() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [PagedReposStub.self]

        let projects = try await XCConnectorGithub.fetchProjectsOfAccount(token: "test", sessionManager: URLSession(configuration: config))

        XCTAssertEqual(projects?.compactMap(\.projectId), (1...PagedReposStub.total).map { "owner/repo\($0)" })
    }



    /*
    func testGeoJSONDecoderDecodesQuake() throws {
        let encoder = JSONEncoder()
           
        let run = XCWorkflow.preview1.asStruct()
   
        _ = XCWorkflow.fromStruct(run)
           
           let data = try encoder.encode(run)
           let decodedStructure = try JSONSerialization.jsonObject(with: data, options: .allowFragments)
        print(decodedStructure)
        

       }


   
       func testGeoJSONDecoderDecodesGeoJSON() throws {
           let decoder = JSONDecoder()
           decoder.dateDecodingStrategy = .millisecondsSince1970
           let decoded = try decoder.decode(GeoJSON.self, from: testQuakesData)


           XCTAssertEqual(decoded.quakes.count, 6)
           XCTAssertEqual(decoded.quakes[0].code, "73649170")


           let expectedSeconds = TimeInterval(1636129710550) / 1000
           let decodedSeconds = decoded.quakes[0].time.timeIntervalSince1970
           XCTAssertEqual(expectedSeconds, decodedSeconds, accuracy: 0.00001)
       }
     */
}

/// Antwortet wie `GET /user/repos`: 30 Einträge pro Seite, wenn `per_page` fehlt, sonst höchstens 100.
private final class PagedReposStub: URLProtocol {
    static let total = 130

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func number(_ name: String) -> Int? { query.first { $0.name == name }?.value.flatMap(Int.init) }
        let perPage = min(number("per_page") ?? 30, 100)
        let page = number("page") ?? 1
        let repos = (1...Self.total).dropFirst((page - 1) * perPage).prefix(perPage)
            .map { "{\"id\":\($0),\"name\":\"repo\($0)\",\"full_name\":\"owner/repo\($0)\"}" }

        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("[\(repos.joined(separator: ","))]".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}
