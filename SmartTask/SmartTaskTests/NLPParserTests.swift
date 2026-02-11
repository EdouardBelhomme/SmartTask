//
//  NLPParserTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 28/01/2026.
//

import Testing
@testable import SmartTask

@MainActor
@Test
func parse_dateExtraction() {
    let parser = NLPParser()
    let input = "Buy milk tomorrow"
    
    let result = parser.parse(input)
    
    #expect(result.date != nil)
    #expect(result.title.contains("Buy milk"))
    #expect(!result.title.contains("tomorrow"))
}

@MainActor
@Test
func parse_complexDate() {
    let parser = NLPParser()
    let inputs = [
        "Meeting Friday at 2pm",
        "Gym next Monday",
        "Call doctor today at 5pm"
    ]
    
    for input in inputs {
        let result = parser.parse(input)
        #expect(result.date != nil, "Failed to extract date from: \(input)")
        #expect(!result.title.isEmpty)
    }
}

@MainActor
@Test
func parse_categoryDetection() {
    let parser = NLPParser()
    let testCases = [
        ("Buy bread", "Shopping"),
        ("Project deadline", "Work"),
        ("Doctor appointment", "Health")
    ]
    
    for (input, expectedCategory) in testCases {
        let result = parser.parse(input)
        #expect(result.category == expectedCategory, "Failed to detect category for: \(input)")
    }
}

@MainActor
@Test
func parseComplexIntent() {
    let parser = NLPParser()
    let input = "Buy milk and Call Michel tomorrow"
    
    let results = parser.parseComplexIntent(input)
    
    #expect(results.count == 2)
    #expect(results[0].title.contains("Buy milk"))
    #expect(results[1].title.contains("Call Michel"))
}
