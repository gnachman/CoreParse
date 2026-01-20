// CPGrammar.swift - Type-safe grammar DSL for CoreParse
//
// This file provides a Swift DSL for building grammars that integrates with
// CoreParse's Objective-C parser infrastructure.

import Foundation

// MARK: - Core Protocols

/// A term in a grammar that can appear on the right-hand side of a production rule.
public protocol CPGrammarTerm {
    associatedtype Parsed
    var termName: String { get }
}

/// A symbol (rule or token) in the grammar.
public protocol CPSymbol: CPGrammarTerm where Parsed == Self {
    static var name: String { get }
    init()
}

extension CPSymbol {
    public var termName: String { Self.name }
}

/// A non-terminal rule in the grammar.
public protocol CPRule: CPSymbol {}

/// A terminal token in the grammar.
public protocol CPToken: CPSymbol {}

// MARK: - Obj-C Token Conversion

/// Protocol for types that can be converted from Obj-C token values.
///
/// Implement this protocol on your custom token types to enable automatic
/// conversion from Obj-C tokens produced by custom recognizers.
///
/// Example:
/// ```swift
/// struct MyCustomToken: CPToken, CPObjCTokenConvertible {
///     static let name = "MyToken"
///     let value: String
///
///     init() { self.value = "" }
///     init(value: String) { self.value = value }
///
///     init?(objcValue: Any) {
///         guard let token = objcValue as? MyObjCTokenType else {
///             return nil
///         }
///         self.value = token.stringValue
///     }
/// }
/// ```
public protocol CPObjCTokenConvertible {
    /// Attempts to create an instance from an Obj-C token value.
    ///
    /// - Parameter objcValue: The value from the Obj-C boundary (typically a CPToken subclass)
    /// - Returns: A new instance if conversion succeeds, nil otherwise
    init?(objcValue: Any)
}

// MARK: - String Literals

/// Represents a literal string token matched in the input.
public struct CPLit: CPToken, CPObjCTokenConvertible {
    public static var name: String { "<lit>" }
    public let value: String
    public init() { self.value = "" }
    public init(_ value: String) { self.value = value }

    public init?(objcValue: Any) {
        if let str = objcValue as? String {
            self.value = str
        } else if let kwToken = objcValue as? CPKeywordToken {
            self.value = kwToken.keyword
        } else {
            return nil
        }
    }
}

// MARK: - Built-in Token Types

/// Matches 'Number' tokens produced by CPNumberRecogniser.
/// Wraps the numeric value from the input.
public struct CPNumber: CPToken, CPObjCTokenConvertible {
    public static let name = "Number"
    public let value: NSNumber

    public init() { self.value = 0 }
    public init(_ value: NSNumber) { self.value = value }
    public init(_ value: Int) { self.value = NSNumber(value: value) }
    public init(_ value: Double) { self.value = NSNumber(value: value) }

    public init?(objcValue: Any) {
        guard let numToken = objcValue as? CPNumberToken else {
            return nil
        }
        self.value = numToken.numberValue
    }
}

/// Matches 'Identifier' tokens produced by CPIdentifierRecogniser.
/// Wraps the identifier string from the input.
public struct CPIdentifier: CPToken, CPObjCTokenConvertible {
    public static let name = "Identifier"
    /// The identifier string (e.g., variable name, function name)
    public let identifier: String

    public init() { self.identifier = "" }
    public init(_ identifier: String) { self.identifier = identifier }

    public init?(objcValue: Any) {
        guard let idToken = objcValue as? CPIdentifierToken else {
            return nil
        }
        self.identifier = idToken.identifier
    }
}

/// Matches quoted tokens produced by CPQuotedRecogniser.
/// Unlike other tokens, the token name is specified per-instance.
public struct CPQuoted: CPGrammarTerm, CPObjCTokenConvertible {
    public typealias Parsed = CPQuoted

    /// The content inside the quotes (without the quotes themselves)
    public let content: String
    /// The opening quote character/string (e.g., "\"", "'", "/*")
    public let quoteType: String
    /// The token name used in BNF (e.g., "String", "Comment")
    public let tokenName: String

    public var termName: String { tokenName }
    public var bnfName: String { "'\(tokenName)'" }

    public init() {
        self.content = ""
        self.quoteType = ""
        self.tokenName = "Quoted"
    }

    public init(content: String, quoteType: String, tokenName: String) {
        self.content = content
        self.quoteType = quoteType
        self.tokenName = tokenName
    }

    /// Creates a CPQuoted term for use in grammar rules.
    /// The tokenName determines what appears in BNF (e.g., 'String').
    public init(tokenName: String) {
        self.content = ""
        self.quoteType = ""
        self.tokenName = tokenName
    }

    public init?(objcValue: Any) {
        guard let quotedToken = objcValue as? CPQuotedToken else {
            return nil
        }
        self.content = quotedToken.content
        self.quoteType = quotedToken.quoteType
        self.tokenName = quotedToken.name
    }
}

extension String: CPGrammarTerm {
    public typealias Parsed = CPLit
    public var termName: String { self }
}

// MARK: - Optional Groups (macOS 14.0+)

/// The result of matching an optional group - contains either the tuple of values or nil.
@available(macOS 14.0, *)
public struct CPOptionalMatch<each T> {
    public let values: (repeat each T)?

    public init(_ values: (repeat each T)?) {
        self.values = values
    }

    public func map<R>(_ transform: (repeat each T) -> R) -> R? {
        guard let values else { return nil }
        return transform(repeat each values)
    }
}

/// An optional group of grammar terms: (A B C)?
@available(macOS 14.0, *)
public struct CPOptionalGroup<each T: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPOptionalMatch<repeat (each T).Parsed>
    let names: [String]
    public var termName: String { "(\(names.joined(separator: " ")))?" }

    public init(_ terms: repeat each T) {
        var names: [String] = []
        repeat names.append((each terms).termName)
        self.names = names
    }
}

/// Creates an optional group from the given terms.
@available(macOS 14.0, *)
public func opt<each T: CPGrammarTerm>(_ terms: repeat each T) -> CPOptionalGroup<repeat each T> {
    CPOptionalGroup(repeat each terms)
}

// MARK: - Repetition (macOS 14.0+)

/// The result of matching zero or more repetitions.
@available(macOS 14.0, *)
public struct CPManyMatch<each T> {
    public let elements: [(repeat each T)]
    public var isEmpty: Bool { elements.isEmpty }
    public var count: Int { elements.count }
}

/// The result of matching one or more repetitions.
@available(macOS 14.0, *)
public struct CPSomeMatch<each T> {
    public let elements: [(repeat each T)]
    public var first: (repeat each T) { elements[0] }
    public var rest: [(repeat each T)] { Array(elements.dropFirst()) }
    public var count: Int { elements.count }
}

/// Zero or more repetitions: (A B)*
@available(macOS 14.0, *)
public struct CPMany<each T: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPManyMatch<repeat (each T).Parsed>
    let names: [String]
    public var termName: String { "(\(names.joined(separator: " ")))*" }

    public init(_ terms: repeat each T) {
        var names: [String] = []
        repeat names.append((each terms).termName)
        self.names = names
    }
}

/// One or more repetitions: (A B)+
@available(macOS 14.0, *)
public struct CPSome<each T: CPGrammarTerm>: CPGrammarTerm {
    public typealias Parsed = CPSomeMatch<repeat (each T).Parsed>
    let names: [String]
    public var termName: String { "(\(names.joined(separator: " ")))+" }

    public init(_ terms: repeat each T) {
        var names: [String] = []
        repeat names.append((each terms).termName)
        self.names = names
    }
}

/// Creates a zero-or-more repetition group.
@available(macOS 14.0, *)
public func many<each T: CPGrammarTerm>(_ terms: repeat each T) -> CPMany<repeat each T> {
    CPMany(repeat each terms)
}

/// Creates a one-or-more repetition group.
@available(macOS 14.0, *)
public func some<each T: CPGrammarTerm>(_ terms: repeat each T) -> CPSome<repeat each T> {
    CPSome(repeat each terms)
}

// MARK: - Boxing for Obj-C Boundary

/// Box for passing Swift values through Objective-C.
@objc public class CPBox: NSObject {
    public let value: Any

    public init(_ value: Any) {
        self.value = value
        super.init()
    }

    public func unbox<T>(as type: T.Type = T.self) -> T {
        value as! T
    }
}

// MARK: - BNF Name Generation

extension CPRule {
    static var bnfName: String { "<\(name)>" }
}

extension CPToken {
    static var bnfName: String { "'\(name)'" }
}

extension String {
    var bnfName: String { "'\(self)'" }
}

/// Converts a term name to BNF format.
func toBnfFormat(_ name: String) -> String {
    // Already in BNF format
    if name.hasPrefix("<") || name.hasPrefix("'") || name.hasPrefix("(") {
        return name
    }
    // Short strings (1-2 chars) or strings with punctuation are likely literals
    if name.count <= 2 || name.contains(where: { !$0.isLetter && !$0.isNumber && $0 != "_" }) {
        return "'\(name)'"
    }
    // Otherwise assume it's a rule reference
    return "<\(name)>"
}

@available(macOS 14.0, *)
extension CPOptionalGroup {
    var bnfName: String {
        let innerNames = names.map { toBnfFormat($0) }
        return "(\(innerNames.joined(separator: " ")))?"
    }
}

@available(macOS 14.0, *)
extension CPMany {
    var bnfName: String {
        let innerNames = names.map { toBnfFormat($0) }
        return "(\(innerNames.joined(separator: " ")))*"
    }
}

@available(macOS 14.0, *)
extension CPSome {
    var bnfName: String {
        let innerNames = names.map { toBnfFormat($0) }
        return "(\(innerNames.joined(separator: " ")))+"
    }
}

// MARK: - Helper Protocols for Type Checking

protocol CPOptionalGroupProtocol { var bnfName: String { get } }
protocol CPManyProtocol { var bnfName: String { get } }
protocol CPSomeProtocol { var bnfName: String { get } }

@available(macOS 14.0, *)
extension CPOptionalGroup: CPOptionalGroupProtocol {}
@available(macOS 14.0, *)
extension CPMany: CPManyProtocol {}
@available(macOS 14.0, *)
extension CPSome: CPSomeProtocol {}

// MARK: - Optional Match Unboxing Protocol

/// Protocol for types that can be constructed from Obj-C boundary values for optional groups.
/// The parser produces NSNull for absent optionals, or an array of children for present optionals.
public protocol CPOptionalMatchConvertible {
    /// Creates an instance from an Obj-C value (NSNull for absent, array for present).
    init(objcValue: Any)
}

// MARK: - Many/Some Match Unboxing Protocols

/// Protocol for types that can be constructed from Obj-C boundary values for many (zero-or-more) groups.
/// The parser produces an array of arrays, where each inner array contains the children of one repetition.
public protocol CPManyMatchConvertible {
    /// Creates an instance from an Obj-C value (array of repetition children).
    init(objcValue: Any)
}

/// Protocol for types that can be constructed from Obj-C boundary values for some (one-or-more) groups.
/// The parser produces an array of arrays, where each inner array contains the children of one repetition.
public protocol CPSomeMatchConvertible {
    /// Creates an instance from an Obj-C value (array of repetition children).
    init(objcValue: Any)
}

// MARK: - Unboxing Helper

/// Unboxes a value from the Obj-C boundary.
/// Converts Obj-C token types to their Swift wrapper equivalents using the
/// CPObjCTokenConvertible protocol for extensibility.
func unbox<T>(_ value: Any) -> T {
    // Handle CPBox wrapping
    if let box = value as? CPBox {
        guard let result = box.value as? T else {
            fatalError("CPGrammarBuilder unbox: Cannot convert boxed value of type \(type(of: box.value)) to \(T.self)")
        }
        return result
    }

    // Handle optional match types (NSNull for absent, array for present)
    if let optionalMatchType = T.self as? any CPOptionalMatchConvertible.Type {
        guard let result = optionalMatchType.init(objcValue: value) as? T else {
            fatalError("CPGrammarBuilder unbox: Failed to construct \(T.self) from optional match value")
        }
        return result
    }

    // Handle many match types (array of repetition children)
    if let manyMatchType = T.self as? any CPManyMatchConvertible.Type {
        guard let result = manyMatchType.init(objcValue: value) as? T else {
            fatalError("CPGrammarBuilder unbox: Failed to construct \(T.self) from many match value")
        }
        return result
    }

    // Handle some match types (array of repetition children)
    if let someMatchType = T.self as? any CPSomeMatchConvertible.Type {
        guard let result = someMatchType.init(objcValue: value) as? T else {
            fatalError("CPGrammarBuilder unbox: Failed to construct \(T.self) from some match value")
        }
        return result
    }

    // Try protocol-based conversion for types conforming to CPObjCTokenConvertible
    // This allows both built-in types and custom user types to define their conversion
    if let convertibleType = T.self as? any CPObjCTokenConvertible.Type,
       let converted = convertibleType.init(objcValue: value) {
        guard let result = converted as? T else {
            fatalError("CPGrammarBuilder unbox: Failed to convert \(type(of: converted)) to \(T.self)")
        }
        return result
    }

    // Pass through existing CPToken instances
    if let token = value as? any CPToken {
        guard let result = token as? T else {
            fatalError("CPGrammarBuilder unbox: Cannot convert token of type \(type(of: token)) to \(T.self)")
        }
        return result
    }

    // Direct casting fallback with helpful error
    guard let result = value as? T else {
        fatalError("CPGrammarBuilder unbox: Cannot convert value of type \(type(of: value)) to \(T.self). " +
                   "If this is a custom token type, ensure it conforms to CPObjCTokenConvertible.")
    }
    return result
}

// MARK: - Grammar DSL

/// The main grammar builder that wraps CPGrammarProcessor.
/// Named CPGrammarBuilder to avoid collision with Obj-C CPGrammar class.
public struct CPGrammarBuilder {
    public let processor: CPGrammarProcessor

    public init(processor: CPGrammarProcessor) {
        self.processor = processor
    }
}

// MARK: - Parameter Pack Add (macOS 14.0+)

/// Helper class for consuming array elements sequentially during parameter pack expansion.
private class ArrayUnboxer {
    private let array: [Any]
    private var index = 0

    init(_ array: [Any]) {
        self.array = array
    }

    func next<T>() -> T {
        defer { index += 1 }
        return unbox(array[index])
    }
}

@available(macOS 14.0, *)
extension CPGrammarBuilder {
    /// Adds a production rule using parameter packs for type-safe variadic terms.
    ///
    /// Example:
    /// ```swift
    /// grammar.add(Expr(), "+", Term()) { lhs, _, rhs in
    ///     AddExpr(left: lhs, right: rhs)
    /// }
    /// ```
    public func add<LHS: CPRule, each T: CPGrammarTerm>(
        _ terms: repeat each T,
        yield transform: @escaping (repeat (each T).Parsed) -> LHS
    ) {
        var bnfTerms: [String] = []
        repeat bnfTerms.append(getBnfName(each terms))
        // LHS uses plain name (not <name>), RHS uses BNF format
        let bnf = "\(LHS.name) ::= \(bnfTerms.joined(separator: " "))"

        // Capture terms tuple to use pack reference in closure
        let capturedTerms = (repeat each terms)

        processor.addProductionRule(bnf) { syntaxTree in
            let children = syntaxTree!.children!
            let unboxer = ArrayUnboxer(children)

            // Use captured terms to guide type inference via pack expansion
            func unboxFor<U: CPGrammarTerm>(_ term: U) -> U.Parsed {
                unboxer.next()
            }
            let result = transform(repeat unboxFor(each capturedTerms))
            return CPBox(result)
        }
    }
}

/// Gets the BNF name for a grammar term.
func getBnfName<T: CPGrammarTerm>(_ term: T) -> String {
    if let opt = term as? any CPOptionalGroupProtocol {
        return opt.bnfName
    }
    if let many = term as? any CPManyProtocol {
        return many.bnfName
    }
    if let some = term as? any CPSomeProtocol {
        return some.bnfName
    }
    if let str = term as? String {
        return str.bnfName
    }
    // Handle CPQuoted specially (instance-based name)
    if let quoted = term as? CPQuoted {
        return quoted.bnfName
    }
    if let rule = term as? any CPRule {
        return "<\(type(of: rule).name)>"
    }
    if let token = term as? any CPToken {
        return "'\(type(of: token).name)'"
    }
    return term.termName
}
