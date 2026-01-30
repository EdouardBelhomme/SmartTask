//
//  NLPParserTests.swift
//  SmartTaskTests
//
//  Created by BMad Agent on 28/01/2026.
//

import XCTest
@testable import SmartTask

final class NLPParserTests: XCTestCase {
    
    var parser: NLPParser!
    
    override func setUp() {
        super.override()
        parser = NLPParser()
    }
    
    func test_parse_dateExtraction() {
        // Given
        let input = "Buy milk tomorrow"
        
        // When
        let result = parser.parse(input)
        
        // Then
        XCTAssertNotNil(result.date)
        XCTAssertTrue(result.title.contains("Buy milk"))
        XCTAssertFalse(result.title.contains("tomorrow"))
    }
    
    func test_parse_complexDate() {
        // Note: Dates depend on the execution time, so we check if a date is present
        let inputs = [
            "Meeting Friday at 2pm",
            "Gym next Monday",
            "Call doctor today at 5pm"
        ]
        
        for input in inputs {
            let result = parser.parse(input)
            XCTAssertNotNil(result.date, "Failed to extract date from: \(input)")
            XCTAssertFalse(result.title.isEmpty)
        }
    }
    
    func test_parse_categoryDetection() {
        let testCases = [
            ("Buy bread", "Shopping"),
            ("Project deadline", "Work"),
            ("Doctor appointment", "Health")
        ]
        
        for (input, expectedCategory) in testCases {
            let result = parser.parse(input)
            XCTAssertEqual(result.category, expectedCategory, "Failed to detect category for: \(input)")
        }
    }
    
    func test_parseComplexIntent() {
        // Given
        let input = "Buy milk and Call Michel tomorrow"
        
        // When
        let results = parser.parseComplexIntent(input)
        
        // Then
        XCTAssertEqual(results.count, 2)
        XCTAssertTrue(results[0].title.contains("Buy milk"))
        XCTAssertTrue(results[1].title.contains("Call Michel"))
    }
}
