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

