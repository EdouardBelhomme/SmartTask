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
    var recurrence: String? // "daily", "weekly", "monthly", "yearly"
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
            "en": ["book", "movie", "game", "home", "friend", "family", "read", "watch", "hobby", "dinner", "relax", "clean", "trash", "laundry", "dishes", "garden", "cook", "grocery"],
            "fr": ["livre", "film", "jeu", "maison", "ami", "famille", "lire", "regarder", "passion", "dîner", "repas", "balade", "dormir", "coucher", "lit", "poubelle", "ménage", "vaisselle", "linge", "jardin", "cuisine", "rangement", "aspirateur", "repassage", "sortir"],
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
        
        // Detect recurrence on the FULL text before splitting,
        // so "aspirateur et vaisselle tous les jours" propagates to all segments
        let globalRecurrence = detectRecurrence(text)
        
        var results = segments.map { parse($0) }
        
        // Propagate global recurrence to all segments that don't have their own
        if let recurrence = globalRecurrence {
            for i in results.indices {
                if results[i].recurrence == nil {
                    results[i].recurrence = recurrence
                    // Also strip recurrence markers from title
                    results[i].title = stripRecurrenceMarkers(results[i].title)
                    results[i].title = normalizeText(results[i].title)
                }
            }
        }
        
        return results
    }
    
    func parse(_ text: String) -> ParsedTask {
        let processingText = text
        var detectedDate: Date? = nil
        
        // 1. Date Extraction (Save original text for title/details split before stripping date)
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        let range = NSRange(location: 0, length: processingText.utf16.count)
        
        if let match = detector?.firstMatch(in: processingText, options: [], range: range) {
            detectedDate = match.date
        }
        
        // 2. Recurrence Detection
        let recurrence = detectRecurrence(processingText)
        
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
        // Strip recurrence markers from title and details
        if recurrence != nil {
            cleanTitle = stripRecurrenceMarkers(cleanTitle)
            cleanTitle = normalizeText(cleanTitle)
            if let currentDetails = cleanDetails {
                let strippedDetails = stripRecurrenceMarkers(currentDetails)
                let normalizedDetails = normalizeText(strippedDetails)
                cleanDetails = normalizedDetails.isEmpty ? nil : normalizedDetails
            }
        }
        
        return ParsedTask(title: cleanTitle, details: cleanDetails, date: detectedDate, category: category, recurrence: recurrence)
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
    
    private func detectRecurrence(_ text: String) -> String? {
        let lower = text.lowercased()
        
        // --- Daily ---
        let dailyPatterns = [
            "tous les jours", "chaque jour", "quotidien",
            "every day", "daily", "each day"
        ]
        for p in dailyPatterns {
            if lower.contains(p) { return "daily" }
        }
        
        // --- Weekly (explicit or day-of-week) ---
        let weeklyPatterns = [
            "chaque semaine", "toutes les semaines", "hebdomadaire",
            "every week", "weekly", "each week"
        ]
        for p in weeklyPatterns {
            if lower.contains(p) { return "weekly" }
        }
        
        // "tous les lundis/mardis/mercredis/..." => weekly
        let frDays = ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"]
        let enDays = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]
        
        for day in frDays {
            if lower.contains("tous les \(day)") || lower.contains("chaque \(day)") {
                return "weekly"
            }
        }
        for day in enDays {
            if lower.contains("every \(day)") || lower.contains("each \(day)") {
                return "weekly"
            }
        }
        
        // --- Monthly ---
        let monthlyPatterns = [
            "tous les mois", "chaque mois", "mensuel",
            "every month", "monthly", "each month"
        ]
        for p in monthlyPatterns {
            if lower.contains(p) { return "monthly" }
        }
        
        // --- Yearly ---
        let yearlyPatterns = [
            "tous les ans", "chaque année", "annuel",
            "every year", "yearly", "annually", "each year"
        ]
        for p in yearlyPatterns {
            if lower.contains(p) { return "yearly" }
        }
        
        return nil
    }
    
    private func stripRecurrenceMarkers(_ text: String) -> String {
        var result = text
        
        // French day-based patterns: "tous les mercredis", "chaque lundi"
        let frDays = ["lundis?", "mardis?", "mercredis?", "jeudis?", "vendredis?", "samedis?", "dimanches?"]
        for day in frDays {
            let patterns = [
                "tous les \(day)",
                "chaque \(day)"
            ]
            for p in patterns {
                if let regex = try? NSRegularExpression(pattern: p, options: .caseInsensitive) {
                    let range = NSRange(location: 0, length: result.utf16.count)
                    result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: "")
                }
            }
        }
        
        // English day-based patterns: "every Saturday", "each Monday"
        let enDays = ["mondays?", "tuesdays?", "wednesdays?", "thursdays?", "fridays?", "saturdays?", "sundays?"]
        for day in enDays {
            let patterns = [
                "every \(day)",
                "each \(day)"
            ]
            for p in patterns {
                if let regex = try? NSRegularExpression(pattern: p, options: .caseInsensitive) {
                    let range = NSRange(location: 0, length: result.utf16.count)
                    result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: "")
                }
            }
        }
        
        // General recurrence phrases (order matters: longest first)
        let phrases = [
            // French
            "toutes les semaines", "tous les jours", "tous les mois", "tous les ans",
            "chaque semaine", "chaque jour", "chaque mois", "chaque année",
            "hebdomadaire", "quotidienne?", "mensuelle?", "annuelle?",
            // English
            "every day", "every week", "every month", "every year",
            "each day", "each week", "each month", "each year",
            "daily", "weekly", "monthly", "yearly", "annually"
        ]
        
        for phrase in phrases {
            if let regex = try? NSRegularExpression(pattern: phrase, options: .caseInsensitive) {
                let range = NSRange(location: 0, length: result.utf16.count)
                result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: "")
            }
        }
        
        // Clean up double spaces and trim
        while result.contains("  ") { result = result.replacingOccurrences(of: "  ", with: " ") }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Subtask Detection (V3)
    
    /// Detects subtask candidates from structured text input.
    /// Supports:
    /// - Bullet lists: lines starting with "-", "•", "[ ]", "*"
    /// - Inline lists: "Title: item1; item2; item3" or "Title: item1, item2, item3"
    /// Returns nil if no pattern detected.
    func detectSubtaskCandidates(_ text: String) -> (title: String, subtasks: [String])? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        
        // --- Pattern 1: Bullet list ---
        let lines = trimmed.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }
        let bulletPrefixes = ["-", "•", "[ ]", "* "]
        
        var titleLine: String? = nil
        var bulletItems: [String] = []
        
        for line in lines {
            let isBullet = bulletPrefixes.contains(where: { line.hasPrefix($0) })
            if isBullet {
                // Strip the bullet prefix
                var item = line
                for prefix in bulletPrefixes {
                    if item.hasPrefix(prefix) {
                        item = String(item.dropFirst(prefix.count))
                        break
                    }
                }
                let cleaned = item.trimmingCharacters(in: .whitespacesAndNewlines)
                if !cleaned.isEmpty {
                    bulletItems.append(cleaned)
                }
            } else if !line.isEmpty && titleLine == nil && bulletItems.isEmpty {
                // First non-empty non-bullet line is the title
                // Remove trailing colon if present
                titleLine = line.hasSuffix(":") ? String(line.dropLast()).trimmingCharacters(in: .whitespaces) : line
            }
        }
        
        if bulletItems.count >= 2, let title = titleLine {
            return (title: title, subtasks: bulletItems)
        }
        
        // --- Pattern 2: Inline list with semicolons ---
        // "Préparer voyage: billets; hôtel; valise"
        if let colonRange = trimmed.range(of: ":"), !trimmed.contains("\n") {
            let title = String(trimmed[trimmed.startIndex..<colonRange.lowerBound]).trimmingCharacters(in: .whitespaces)
            let rest = String(trimmed[colonRange.upperBound...]).trimmingCharacters(in: .whitespaces)
            
            // Try semicolons first
            let semicolonItems = rest.components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            if semicolonItems.count >= 2 && !title.isEmpty {
                return (title: title, subtasks: semicolonItems)
            }
            
            // Try commas (only if 2+ items and no ambiguity)
            let commaItems = rest.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            if commaItems.count >= 2 && !title.isEmpty {
                return (title: title, subtasks: commaItems)
            }
        }
        
        return nil
    }
}
