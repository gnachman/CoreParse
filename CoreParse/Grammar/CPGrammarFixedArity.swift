// CPGrammarFixedArity.swift - Fixed-arity types for macOS 12-13 compatibility
//
// This file provides fixed-arity versions of optional groups, many, and some
// for compatibility with macOS 12-13. These can be removed when the deployment
// target is raised to macOS 14.0+, which supports parameter packs.
//
// When upgrading to macOS 14+:
// 1. Delete this file
// 2. Remove @available(macOS 14.0, *) from the parameter pack versions in CPGrammar.swift
// 3. Update code using fixed-arity types:
//    - CPOptionalMatch1<T> -> CPOptionalMatch<T>
//    - CPManyMatch2<A, B> -> CPManyMatch<A, B>
//    - etc.

import Foundation

// MARK: - Fixed-Arity Optional Match Types

/// Result of matching a 1-element optional group.
public struct CPOptionalMatch1<T1>: CPOptionalMatchConvertible {
    public let value: T1?
    public init(_ value: T1?) { self.value = value }
    public func map<R>(_ transform: (T1) -> R) -> R? {
        guard let value else { return nil }
        return transform(value)
    }

    public init(objcValue: Any) {
        if objcValue is NSNull {
            self.value = nil
        } else if let outerArray = objcValue as? [Any], outerArray.count == 1,
                  let children = outerArray[0] as? [Any], children.count >= 1 {
            // Parser wraps optional groups in an extra array level
            self.value = unbox(children[0])
        } else if let children = objcValue as? [Any], children.count >= 1 {
            self.value = unbox(children[0])
        } else {
            self.value = nil
        }
    }
}

/// Result of matching a 2-element optional group.
public struct CPOptionalMatch2<T1, T2>: CPOptionalMatchConvertible {
    public let values: (T1, T2)?
    public init(_ values: (T1, T2)?) { self.values = values }
    public func map<R>(_ transform: (T1, T2) -> R) -> R? {
        guard let values else { return nil }
        return transform(values.0, values.1)
    }

    public init(objcValue: Any) {
        if objcValue is NSNull {
            self.values = nil
        } else if let outerArray = objcValue as? [Any], outerArray.count == 1,
                  let children = outerArray[0] as? [Any], children.count >= 2 {
            // Parser wraps optional groups in an extra array level
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            self.values = (v1, v2)
        } else if let children = objcValue as? [Any], children.count >= 2 {
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            self.values = (v1, v2)
        } else {
            self.values = nil
        }
    }
}

/// Result of matching a 3-element optional group.
public struct CPOptionalMatch3<T1, T2, T3>: CPOptionalMatchConvertible {
    public let values: (T1, T2, T3)?
    public init(_ values: (T1, T2, T3)?) { self.values = values }
    public func map<R>(_ transform: (T1, T2, T3) -> R) -> R? {
        guard let values else { return nil }
        return transform(values.0, values.1, values.2)
    }

    public init(objcValue: Any) {
        if objcValue is NSNull {
            self.values = nil
        } else if let outerArray = objcValue as? [Any], outerArray.count == 1,
                  let children = outerArray[0] as? [Any], children.count >= 3 {
            // Parser wraps optional groups in an extra array level
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            let v3: T3 = unbox(children[2])
            self.values = (v1, v2, v3)
        } else if let children = objcValue as? [Any], children.count >= 3 {
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            let v3: T3 = unbox(children[2])
            self.values = (v1, v2, v3)
        } else {
            self.values = nil
        }
    }
}

/// Result of matching a 4-element optional group.
public struct CPOptionalMatch4<T1, T2, T3, T4>: CPOptionalMatchConvertible {
    public let values: (T1, T2, T3, T4)?
    public init(_ values: (T1, T2, T3, T4)?) { self.values = values }
    public func map<R>(_ transform: (T1, T2, T3, T4) -> R) -> R? {
        guard let values else { return nil }
        return transform(values.0, values.1, values.2, values.3)
    }

    public init(objcValue: Any) {
        if objcValue is NSNull {
            self.values = nil
        } else if let outerArray = objcValue as? [Any], outerArray.count == 1,
                  let children = outerArray[0] as? [Any], children.count >= 4 {
            // Parser wraps optional groups in an extra array level
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            let v3: T3 = unbox(children[2])
            let v4: T4 = unbox(children[3])
            self.values = (v1, v2, v3, v4)
        } else if let children = objcValue as? [Any], children.count >= 4 {
            let v1: T1 = unbox(children[0])
            let v2: T2 = unbox(children[1])
            let v3: T3 = unbox(children[2])
            let v4: T4 = unbox(children[3])
            self.values = (v1, v2, v3, v4)
        } else {
            self.values = nil
        }
    }
}

// MARK: - Fixed-Arity Optional Group Types

/// A 1-element optional group: (A)?
public struct CPOptionalGroup1<A: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPOptionalMatch1<A.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))?" }
    public init(_ a: A) { self.bnfNames = [getBnfName(a)] }
}

/// A 2-element optional group: (A B)?
public struct CPOptionalGroup2<A: CPGrammarTerm, B: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPOptionalMatch2<A.Parsed, B.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))?" }
    public init(_ a: A, _ b: B) { self.bnfNames = [getBnfName(a), getBnfName(b)] }
}

/// A 3-element optional group: (A B C)?
public struct CPOptionalGroup3<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPOptionalMatch3<A.Parsed, B.Parsed, C.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))?" }
    public init(_ a: A, _ b: B, _ c: C) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c)] }
}

/// A 4-element optional group: (A B C D)?
public struct CPOptionalGroup4<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPOptionalMatch4<A.Parsed, B.Parsed, C.Parsed, D.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))?" }
    public init(_ a: A, _ b: B, _ c: C, _ d: D) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c), getBnfName(d)] }
}

// MARK: - Fixed-Arity Optional Group Constructors

/// Creates a 1-element optional group.
public func opt<A: CPGrammarTerm>(_ a: A) -> CPOptionalGroup1<A> {
    CPOptionalGroup1(a)
}

/// Creates a 2-element optional group.
public func opt<A: CPGrammarTerm, B: CPGrammarTerm>(_ a: A, _ b: B) -> CPOptionalGroup2<A, B> {
    CPOptionalGroup2(a, b)
}

/// Creates a 3-element optional group.
public func opt<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>(_ a: A, _ b: B, _ c: C) -> CPOptionalGroup3<A, B, C> {
    CPOptionalGroup3(a, b, c)
}

/// Creates a 4-element optional group.
public func opt<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>(_ a: A, _ b: B, _ c: C, _ d: D) -> CPOptionalGroup4<A, B, C, D> {
    CPOptionalGroup4(a, b, c, d)
}

// MARK: - Fixed-Arity Many Match Types

/// Result of matching zero or more 1-element repetitions.
public struct CPManyMatch1<T1> {
    public let elements: [T1]
    public var isEmpty: Bool { elements.isEmpty }
    public var count: Int { elements.count }
}

/// Result of matching zero or more 2-element repetitions.
public struct CPManyMatch2<T1, T2> {
    public let elements: [(T1, T2)]
    public var isEmpty: Bool { elements.isEmpty }
    public var count: Int { elements.count }
}

/// Result of matching zero or more 3-element repetitions.
public struct CPManyMatch3<T1, T2, T3> {
    public let elements: [(T1, T2, T3)]
    public var isEmpty: Bool { elements.isEmpty }
    public var count: Int { elements.count }
}

/// Result of matching zero or more 4-element repetitions.
public struct CPManyMatch4<T1, T2, T3, T4> {
    public let elements: [(T1, T2, T3, T4)]
    public var isEmpty: Bool { elements.isEmpty }
    public var count: Int { elements.count }
}

// MARK: - Fixed-Arity Some Match Types

/// Result of matching one or more 1-element repetitions.
public struct CPSomeMatch1<T1> {
    public let elements: [T1]
    public var first: T1 { elements[0] }
    public var rest: [T1] { Array(elements.dropFirst()) }
    public var count: Int { elements.count }
}

/// Result of matching one or more 2-element repetitions.
public struct CPSomeMatch2<T1, T2> {
    public let elements: [(T1, T2)]
    public var first: (T1, T2) { elements[0] }
    public var rest: [(T1, T2)] { Array(elements.dropFirst()) }
    public var count: Int { elements.count }
}

/// Result of matching one or more 3-element repetitions.
public struct CPSomeMatch3<T1, T2, T3> {
    public let elements: [(T1, T2, T3)]
    public var first: (T1, T2, T3) { elements[0] }
    public var rest: [(T1, T2, T3)] { Array(elements.dropFirst()) }
    public var count: Int { elements.count }
}

/// Result of matching one or more 4-element repetitions.
public struct CPSomeMatch4<T1, T2, T3, T4> {
    public let elements: [(T1, T2, T3, T4)]
    public var first: (T1, T2, T3, T4) { elements[0] }
    public var rest: [(T1, T2, T3, T4)] { Array(elements.dropFirst()) }
    public var count: Int { elements.count }
}

// MARK: - Fixed-Arity Many Types

/// A 1-element zero-or-more repetition: (A)*
public struct CPMany1<A: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPManyMatch1<A.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))*" }
    public init(_ a: A) { self.bnfNames = [getBnfName(a)] }
}

/// A 2-element zero-or-more repetition: (A B)*
public struct CPMany2<A: CPGrammarTerm, B: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPManyMatch2<A.Parsed, B.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))*" }
    public init(_ a: A, _ b: B) { self.bnfNames = [getBnfName(a), getBnfName(b)] }
}

/// A 3-element zero-or-more repetition: (A B C)*
public struct CPMany3<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPManyMatch3<A.Parsed, B.Parsed, C.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))*" }
    public init(_ a: A, _ b: B, _ c: C) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c)] }
}

/// A 4-element zero-or-more repetition: (A B C D)*
public struct CPMany4<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPManyMatch4<A.Parsed, B.Parsed, C.Parsed, D.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))*" }
    public init(_ a: A, _ b: B, _ c: C, _ d: D) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c), getBnfName(d)] }
}

// MARK: - Fixed-Arity Some Types

/// A 1-element one-or-more repetition: (A)+
public struct CPSome1<A: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPSomeMatch1<A.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))+" }
    public init(_ a: A) { self.bnfNames = [getBnfName(a)] }
}

/// A 2-element one-or-more repetition: (A B)+
public struct CPSome2<A: CPGrammarTerm, B: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPSomeMatch2<A.Parsed, B.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))+" }
    public init(_ a: A, _ b: B) { self.bnfNames = [getBnfName(a), getBnfName(b)] }
}

/// A 3-element one-or-more repetition: (A B C)+
public struct CPSome3<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPSomeMatch3<A.Parsed, B.Parsed, C.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))+" }
    public init(_ a: A, _ b: B, _ c: C) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c)] }
}

/// A 4-element one-or-more repetition: (A B C D)+
public struct CPSome4<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPSomeMatch4<A.Parsed, B.Parsed, C.Parsed, D.Parsed>
    let bnfNames: [String]
    public var termName: String { "(\(bnfNames.joined(separator: " ")))+" }
    public init(_ a: A, _ b: B, _ c: C, _ d: D) { self.bnfNames = [getBnfName(a), getBnfName(b), getBnfName(c), getBnfName(d)] }
}

// MARK: - Fixed-Arity Many/Some Constructors

/// Creates a 1-element zero-or-more repetition.
public func many<A: CPGrammarTerm>(_ a: A) -> CPMany1<A> {
    CPMany1(a)
}

/// Creates a 2-element zero-or-more repetition.
public func many<A: CPGrammarTerm, B: CPGrammarTerm>(_ a: A, _ b: B) -> CPMany2<A, B> {
    CPMany2(a, b)
}

/// Creates a 3-element zero-or-more repetition.
public func many<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>(_ a: A, _ b: B, _ c: C) -> CPMany3<A, B, C> {
    CPMany3(a, b, c)
}

/// Creates a 4-element zero-or-more repetition.
public func many<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>(_ a: A, _ b: B, _ c: C, _ d: D) -> CPMany4<A, B, C, D> {
    CPMany4(a, b, c, d)
}

/// Creates a 1-element one-or-more repetition.
public func some<A: CPGrammarTerm>(_ a: A) -> CPSome1<A> {
    CPSome1(a)
}

/// Creates a 2-element one-or-more repetition.
public func some<A: CPGrammarTerm, B: CPGrammarTerm>(_ a: A, _ b: B) -> CPSome2<A, B> {
    CPSome2(a, b)
}

/// Creates a 3-element one-or-more repetition.
public func some<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>(_ a: A, _ b: B, _ c: C) -> CPSome3<A, B, C> {
    CPSome3(a, b, c)
}

/// Creates a 4-element one-or-more repetition.
public func some<A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>(_ a: A, _ b: B, _ c: C, _ d: D) -> CPSome4<A, B, C, D> {
    CPSome4(a, b, c, d)
}

// MARK: - Fixed-Arity BNF Extensions

extension CPOptionalGroup1 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))?" }
}

extension CPOptionalGroup2 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))?" }
}

extension CPOptionalGroup3 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))?" }
}

extension CPOptionalGroup4 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))?" }
}

extension CPMany1 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))*" }
}

extension CPMany2 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))*" }
}

extension CPMany3 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))*" }
}

extension CPMany4 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))*" }
}

extension CPSome1 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))+" }
}

extension CPSome2 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))+" }
}

extension CPSome3 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))+" }
}

extension CPSome4 {
    var bnfName: String { "(\(bnfNames.joined(separator: " ")))+" }
}

// MARK: - Fixed-Arity Protocol Conformances

extension CPOptionalGroup1: CPOptionalGroupProtocol {}
extension CPOptionalGroup2: CPOptionalGroupProtocol {}
extension CPOptionalGroup3: CPOptionalGroupProtocol {}
extension CPOptionalGroup4: CPOptionalGroupProtocol {}

extension CPMany1: CPManyProtocol {}
extension CPMany2: CPManyProtocol {}
extension CPMany3: CPManyProtocol {}
extension CPMany4: CPManyProtocol {}

extension CPSome1: CPSomeProtocol {}
extension CPSome2: CPSomeProtocol {}
extension CPSome3: CPSomeProtocol {}
extension CPSome4: CPSomeProtocol {}

// MARK: - Many Match Convertible Conformances

extension CPManyMatch1: CPManyMatchConvertible {
    public init(objcValue: Any) {
        // The parser produces an array of arrays, where each inner array has 1 element
        guard let outerArray = objcValue as? [Any] else {
            self.elements = []
            return
        }
        self.elements = outerArray.map { item in
            // Each item is either the element directly, or an array with 1 element
            if let array = item as? [Any], array.count >= 1 {
                return unbox(array[0])
            } else {
                return unbox(item)
            }
        }
    }
}

extension CPManyMatch2: CPManyMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any] else {
            self.elements = []
            return
        }
        self.elements = outerArray.compactMap { item -> (T1, T2)? in
            guard let array = item as? [Any], array.count >= 2 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            return (v1, v2)
        }
    }
}

extension CPManyMatch3: CPManyMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any] else {
            self.elements = []
            return
        }
        self.elements = outerArray.compactMap { item -> (T1, T2, T3)? in
            guard let array = item as? [Any], array.count >= 3 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            let v3: T3 = unbox(array[2])
            return (v1, v2, v3)
        }
    }
}

extension CPManyMatch4: CPManyMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any] else {
            self.elements = []
            return
        }
        self.elements = outerArray.compactMap { item -> (T1, T2, T3, T4)? in
            guard let array = item as? [Any], array.count >= 4 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            let v3: T3 = unbox(array[2])
            let v4: T4 = unbox(array[3])
            return (v1, v2, v3, v4)
        }
    }
}

// MARK: - Some Match Convertible Conformances

extension CPSomeMatch1: CPSomeMatchConvertible {
    public init(objcValue: Any) {
        // The parser produces an array of arrays, where each inner array has 1 element
        guard let outerArray = objcValue as? [Any], !outerArray.isEmpty else {
            fatalError("CPSomeMatch1 requires at least one element")
        }
        self.elements = outerArray.map { item in
            // Each item is either the element directly, or an array with 1 element
            if let array = item as? [Any], array.count >= 1 {
                return unbox(array[0])
            } else {
                return unbox(item)
            }
        }
    }
}

extension CPSomeMatch2: CPSomeMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any], !outerArray.isEmpty else {
            fatalError("CPSomeMatch2 requires at least one element")
        }
        self.elements = outerArray.compactMap { item -> (T1, T2)? in
            guard let array = item as? [Any], array.count >= 2 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            return (v1, v2)
        }
    }
}

extension CPSomeMatch3: CPSomeMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any], !outerArray.isEmpty else {
            fatalError("CPSomeMatch3 requires at least one element")
        }
        self.elements = outerArray.compactMap { item -> (T1, T2, T3)? in
            guard let array = item as? [Any], array.count >= 3 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            let v3: T3 = unbox(array[2])
            return (v1, v2, v3)
        }
    }
}

extension CPSomeMatch4: CPSomeMatchConvertible {
    public init(objcValue: Any) {
        guard let outerArray = objcValue as? [Any], !outerArray.isEmpty else {
            fatalError("CPSomeMatch4 requires at least one element")
        }
        self.elements = outerArray.compactMap { item -> (T1, T2, T3, T4)? in
            guard let array = item as? [Any], array.count >= 4 else { return nil }
            let v1: T1 = unbox(array[0])
            let v2: T2 = unbox(array[1])
            let v3: T3 = unbox(array[2])
            let v4: T4 = unbox(array[3])
            return (v1, v2, v3, v4)
        }
    }
}

// MARK: - Fixed-Arity Grammar Rules

extension CPGrammarBuilder {

    // MARK: - Arity 1

    public func add<LHS: CPRule, A: CPGrammarTerm>(
        _ a: A,
        yield transform: @escaping (A.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            return CPBox(transform(va))
        }
    }

    // MARK: - Arity 2

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm>(
        _ a: A, _ b: B,
        yield transform: @escaping (A.Parsed, B.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            return CPBox(transform(va, vb))
        }
    }

    // MARK: - Arity 3

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            return CPBox(transform(va, vb, vc))
        }
    }

    // MARK: - Arity 4

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C, _ d: D,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed, D.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c)) \(getBnfName(d))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            let vd: D.Parsed = unbox(children[3])
            return CPBox(transform(va, vb, vc, vd))
        }
    }

    // MARK: - Arity 5

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm, E: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C, _ d: D, _ e: E,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed, D.Parsed, E.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c)) \(getBnfName(d)) \(getBnfName(e))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            let vd: D.Parsed = unbox(children[3])
            let ve: E.Parsed = unbox(children[4])
            return CPBox(transform(va, vb, vc, vd, ve))
        }
    }

    // MARK: - Arity 6

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm, E: CPGrammarTerm, F: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed, D.Parsed, E.Parsed, F.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c)) \(getBnfName(d)) \(getBnfName(e)) \(getBnfName(f))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            let vd: D.Parsed = unbox(children[3])
            let ve: E.Parsed = unbox(children[4])
            let vf: F.Parsed = unbox(children[5])
            return CPBox(transform(va, vb, vc, vd, ve, vf))
        }
    }

    // MARK: - Arity 7

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm, E: CPGrammarTerm, F: CPGrammarTerm, G: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed, D.Parsed, E.Parsed, F.Parsed, G.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c)) \(getBnfName(d)) \(getBnfName(e)) \(getBnfName(f)) \(getBnfName(g))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            let vd: D.Parsed = unbox(children[3])
            let ve: E.Parsed = unbox(children[4])
            let vf: F.Parsed = unbox(children[5])
            let vg: G.Parsed = unbox(children[6])
            return CPBox(transform(va, vb, vc, vd, ve, vf, vg))
        }
    }

    // MARK: - Arity 8

    public func add<LHS: CPRule, A: CPGrammarTerm, B: CPGrammarTerm, C: CPGrammarTerm, D: CPGrammarTerm, E: CPGrammarTerm, F: CPGrammarTerm, G: CPGrammarTerm, H: CPGrammarTerm>(
        _ a: A, _ b: B, _ c: C, _ d: D, _ e: E, _ f: F, _ g: G, _ h: H,
        yield transform: @escaping (A.Parsed, B.Parsed, C.Parsed, D.Parsed, E.Parsed, F.Parsed, G.Parsed, H.Parsed) -> LHS
    ) {
        let bnf = "\(LHS.name) ::= \(getBnfName(a)) \(getBnfName(b)) \(getBnfName(c)) \(getBnfName(d)) \(getBnfName(e)) \(getBnfName(f)) \(getBnfName(g)) \(getBnfName(h))"
        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let va: A.Parsed = unbox(children[0])
            let vb: B.Parsed = unbox(children[1])
            let vc: C.Parsed = unbox(children[2])
            let vd: D.Parsed = unbox(children[3])
            let ve: E.Parsed = unbox(children[4])
            let vf: F.Parsed = unbox(children[5])
            let vg: G.Parsed = unbox(children[6])
            let vh: H.Parsed = unbox(children[7])
            return CPBox(transform(va, vb, vc, vd, ve, vf, vg, vh))
        }
    }
}
