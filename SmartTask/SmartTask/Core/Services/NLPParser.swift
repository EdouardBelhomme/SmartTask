//
//  NLPParser.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import Foundation
import NaturalLanguage

struct ParsedTask {
    var title: String
    var details: String?
    var date: Date?
    var category: String?
}

class NLPParser {
    
    // --- CLASSIFICATION HYBRIDE ---
    private let categoryAnchors: [String: [String: [String]]] = [
        "Work": [
            "en": ["work", "business", "meeting", "office", "project", "deadline", "report", "client", "boss", "slide", "email", "presentation", "call"],
            "fr": ["travail", "bureau", "réunion", "projet", "professionnel", "échéance", "rapport", "cr", "client", "slide", "deadline", "mail", "présentation", "appel", "conférence"],
            "es": ["trabajo", "oficina", "reunión", "proyecto", "negocio", "cliente", "informe"],
            "de": ["arbeit", "büro", "meeting", "projekt", "geschäft", "kunde"]
        ],
        "Personal": [
            "en": ["book", "movie", "game", "home", "friend", "family", "read", "watch", "hobby", "dinner", "relax"],
            "fr": ["livre", "film", "jeu", "maison", "ami", "famille", "lire", "regarder", "passion", "dîner", "repas", "balade", "dormir", "coucher", "lit"],
            "es": ["libro", "película", "juego", "casa", "amigo", "familia", "leer"],
            "de": ["buch", "film", "spiel", "haus", "freund", "familie", "lesen"]
        ],
        "Shopping": [
            "en": ["buy", "grocery", "food", "supermarket", "store", "price", "pay", "bread", "milk", "eggs", "list"],
            "fr": ["acheter", "courses", "nourriture", "supermarché", "magasin", "prix", "payer", "pain", "lait", "beurre", "oeufs", "liste"],
            "es": ["comprar", "supermercado", "comida", "tienda"],
            "de": ["kaufen", "supermarkt", "essen", "laden"]
        ],
        "Health": [
            "en": ["doctor", "health", "hospital", "medicine", "gym", "sport", "workout", "dentist", "pharmacy"],
            "fr": ["médecin", "santé", "hôpital", "médicament", "sport", "pharmacie", "docteur", "dentiste", "gym", "entraînement"],
            "es": ["médico", "salud", "hospital", "medicina"],
            "de": ["arzt", "gesundheit", "krankenhaus", "medizin"]
        ]
    ]
    
    private let tagger = NLTagger(tagSchemes: [.lexicalClass, .language, .lemma])
    
    func parseComplexIntent(_ text: String) -> [ParsedTask] {
        tagger.string = text
        if let language = tagger.dominantLanguage {
            tagger.setLanguage(language, range: text.startIndex..<text.endIndex)
        }
        
        var segments: [String] = []
        var currentSegmentStart = text.startIndex
        
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass) { tag, tokenRange in
            let word = String(text[tokenRange]).lowercased()
            
            // We split only if the conjunction is surrounded by enough context (not at start or end)
            if (tag == .conjunction || ["et", "and", "ensuite", "then"].contains(word)) {
                let distanceToStart = text.distance(from: currentSegmentStart, to: tokenRange.lowerBound)
                let distanceToEnd = text.distance(from: tokenRange.upperBound, to: text.endIndex)
                
                // Lowered threshold to 5 characters to allow splitting "Buy milk and..."
                if distanceToStart >= 5 && distanceToEnd >= 5 {
                    let segment = String(text[currentSegmentStart..<tokenRange.lowerBound])
                    segments.append(segment)
                    currentSegmentStart = tokenRange.upperBound
                }
            }
            return true
        }
        
        let lastSegment = String(text[currentSegmentStart..<text.endIndex])
        if !lastSegment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            segments.append(lastSegment)
        }
        
        if segments.isEmpty { segments = [text] }
        return segments.map { parse($0) }
    }
    
    func parse(_ text: String) -> ParsedTask {
        let processingText = text
        var detectedDate: Date? = nil
        
        // 1. Date Extraction (Save original text for title/details split before stripping date)
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        let range = NSRange(location: 0, length: processingText.utf16.count)
        
        if let match = detector?.firstMatch(in: processingText, options: [], range: range) {
            detectedDate = match.date
            // We don't remove the date yet to keep sentence structure for splitting, 
            // but we'll clean the title later.
        }
        
        // 2. Adjust default "evening" time to 22:00
        if let date = detectedDate {
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: date)
            let minute = calendar.component(.minute, from: date)
            if (hour == 18 || hour == 19) && minute == 0 {
                detectedDate = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: date)
            }
        }
        
        // 3. Structural Identification
        let (title, details) = splitTitleAndDetails(processingText)
        
        // 4. Hybrid Categorization
        let fullContentToCheck = title + " " + (details ?? "")
        let category = detectCategory(fullContentToCheck)
        
        // 5. Final Normalization & Reformulation
        var cleanTitle = normalizeText(title)
        
        // Strip date from title if detected
        if let match = detector?.firstMatch(in: cleanTitle, options: [], range: NSRange(location: 0, length: cleanTitle.utf16.count)) {
            if let swiftRange = Range(match.range, in: cleanTitle) {
                cleanTitle.removeSubrange(swiftRange)
                cleanTitle = normalizeText(cleanTitle)
            }
        }
        
        var cleanDetails = details != nil ? normalizeText(details!) : nil
        
        // Strip date from details if detected (prevent redundancy)
        if let currentDetails = cleanDetails,
           let match = detector?.firstMatch(in: currentDetails, options: [], range: NSRange(location: 0, length: currentDetails.utf16.count)) {
            if let swiftRange = Range(match.range, in: currentDetails) {
                var stripped = currentDetails
                stripped.removeSubrange(swiftRange)
                cleanDetails = normalizeText(stripped)
                if cleanDetails?.isEmpty == true { cleanDetails = nil }
            }
        }
        
        return ParsedTask(title: cleanTitle, details: cleanDetails, date: detectedDate, category: category)
    }
    
    private func splitTitleAndDetails(_ text: String) -> (String, String?) {
        tagger.string = text
        var splitIndex: String.Index? = nil
        var wordCount = 0
        
        // Only split if we have enough words to form a meaningful title
        let strongDetailTriggers = ["pour", "avec", "afin", "with", "for", "to"] // Removed "before", "after" as they are often part of the title
        let linkers = ["de", "du", "des", "le", "la", "les", "un", "une", "of", "the", "a", "an", "my", "mon", "ma", "mes"]
        
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass) { tag, tokenRange in
            wordCount += 1
            let word = String(text[tokenRange]).lowercased()
            
            // We need a title of at least 4-5 words before we start splitting into details
            if wordCount > 5 {
                if strongDetailTriggers.contains(word) {
                    splitIndex = tokenRange.lowerBound
                    return false
                }
                
                // Don't split on simple prepositions like "of" or "de"
                if tag == .preposition && !linkers.contains(word) && word.count > 2 {
                    splitIndex = tokenRange.lowerBound
                    return false
                }
            }
            return true
        }
        
        if let index = splitIndex {
            let titlePart = String(text[..<index])
            let detailsPart = String(text[index...])
            return (titlePart, detailsPart)
        }
        return (text, nil)
    }
    
    private func normalizeText(_ input: String) -> String {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 1. Remove trailing date-related determinants (e.g., "ce", "le", "au")
        let trailingScoriaPattern = "\\s+(ce|cet|cette|le|la|les|au|à|en|this|the|at|on|in)$"
        if let regex = try? NSRegularExpression(pattern: trailingScoriaPattern, options: .caseInsensitive) {
            let range = NSRange(location: 0, length: text.utf16.count)
            text = regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: "")
        }
        
        // 2. Clean up punctuation and double spaces
        while text.contains("  ") { text = text.replacingOccurrences(of: "  ", with: " ") }
        let punctuation = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
        text = text.trimmingCharacters(in: punctuation)
        
        if text.count < 2 { return input.trimmingCharacters(in: .whitespacesAndNewlines) }
        
        // 3. Capitalize first letter
        if let first = text.first { text = String(first).uppercased() + text.dropFirst() }
        
        return text
    }
    
    private func detectCategory(_ text: String) -> String? {
        let lowerText = text.lowercased()
        tagger.string = text
        let language = tagger.dominantLanguage ?? .english
        
        let langCode = language.rawValue.prefix(2).lowercased()
        let supportedLang = ["en", "fr", "es", "de"].contains(langCode) ? String(langCode) : "en"
        
        // 1. PRIORITÉ : Recherche par mots-clés exacts (Ancrages)
        for (category, anchorsByLang) in categoryAnchors {
            guard let anchors = anchorsByLang[supportedLang] else { continue }
            for anchor in anchors {
                if lowerText.contains(anchor) {
                    return category
                }
            }
        }
        
        // 2. SECONDAIRE : Recherche par proximité vectorielle (Embeddings)
        var vectorCategory: String? = nil
        if let embedding = NLEmbedding.wordEmbedding(for: language) {
            var significantWords: [String] = []
            tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass) { tag, tokenRange in
                if let tag = tag, [.noun, .verb].contains(tag) {
                    significantWords.append(String(text[tokenRange]).lowercased())
                }
                return true
            }
            
            var bestScore: Double = 2.0
            for (category, anchorsByLang) in categoryAnchors {
                guard let anchors = anchorsByLang[supportedLang] else { continue }
                for userWord in significantWords {
                    for anchor in anchors {
                        let dist = embedding.distance(between: userWord, and: anchor)
                        if dist < 0.8 {
                            if dist < bestScore {
                                bestScore = dist
                                vectorCategory = category
                            }
                        }
                    }
                }
            }
            if bestScore < 0.7 { return vectorCategory }
        }
        
        return vectorCategory
    }
}
