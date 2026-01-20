CoreParse
=========

CoreParse is a parsing library for Mac OS X and iOS.  It supports a wide range of grammars thanks to its shift/reduce parsing schemes.  Currently CoreParse supports SLR, LR(1) and LALR(1) parsers.

For full documentation see http://beelsebob.github.com/CoreParse.

Why Should You use CoreParse
----------------------------

You may wonder why and/or when you should use CoreParse.  There are already a number of parsers available in the wild, why should you use this one?

* Compared to ParseKit:
  * CoreParse supports more languages (LR(1) languages cover all LL(1) languages and more).  In practice, LALR(1) grammars cover most useful languages.
  * CoreParse produces faster parsers.
  * CoreParse parsers and tokenisers can be archived using NSKeyedArchivers to save regenerating them each time your application runs.
  * CoreParse's parsing algorithm is not recursive, meaning it could theoretically deal with much larger hierarchies of language structure without blowing the stack.
* Compared to lex/yacc or flex/bison:
  * While I have no explicitly benchmarked, I would expect parsers produced by lex/yacc or flex/bison to be faster than CoreParse ones.
  * CoreParse does not _require_ you to compile your parser before you start (though it is recommended).
  * CoreParse provides allows you to specify grammars right in your Objective-C source, rather than needing another language, which intermixes C/Obj-C.
  * CoreParse does not use global state, multiple parser instances can be run in parallel (or the same parser instance can parse multiple token streams in parallel).

Where is CoreParse Already Used?
--------------------------------

CoreParse is already used in a major way in at least two projects:

* Francis Chong uses it in his [CSS selector convertor](https://github.com/siuying/CSSSelectorConverter) to parse CSS3
* Matt Mower uses it in his [statec](https://github.com/mmower/statec) project to parse his state machine specifications.
* I use it in [OpenStreetPad](https://github.com/beelsebob/OpenStreetPad/) to parse MapCSS.

If you know of any other places it's been used, please feel free to get in touch.

Parsing Guide
=============

CoreParse is a powerful framework for tokenising and parsing.  This document explains how to create a tokeniser and parser from scratch, and how to use those parsers to create your model data structures for you.  We will follow the same example throughout this document.  This will deal with parsing a simple numerical expression and computing the result.

gavineadie has implemented this entire example, to see full working source see https://github.com/beelsebob/ParseTest/.

Tokenisation
------------

CoreParse's tokenisation class is CPTokeniser.  To specify how tokens are constructed you must add *token recognisers* in order of precidence to the tokeniser.

Our example language will involve several symbols, numbers, whitespace, and comments.  We add these to the tokeniser:

```objective-c
CPTokeniser *tokeniser = [[[CPTokeniser alloc] init] autorelease];
[tokeniser addTokenRecogniser:[CPNumberRecogniser numberRecogniser]];
[tokeniser addTokenRecogniser:[CPWhiteSpaceRecogniser whiteSpaceRecogniser]];
[tokeniser addTokenRecogniser:[CPQuotedRecogniser quotedRecogniserWithStartQuote:@"/*" endQuote:@"*/" name:@"Comment"]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@"+"]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@"-"]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@"*"]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@"/"]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@"("]];
[tokeniser addTokenRecogniser:[CPKeywordRecogniser recogniserForKeyword:@")"]];
```

Note that the comment tokeniser is added before the keyword recogniser for the divide symbol.  This gives it higher precidence, and means that the first slash of a comment will not be recognised as a division.

Next, we add ourself as a delegate to the tokeniser.  We implement the tokeniser delegate methods in such a way that whitespace tokens and comments, although consumed, will not appear in the tokeniser's output:

```objective-c
- (BOOL)tokeniser:(CPTokeniser *)tokeniser shouldConsumeToken:(CPToken *)token
{
    return YES;
}

- (void)tokeniser:(CPTokeniser *)tokeniser requestsToken:(CPToken *)token pushedOntoStream:(CPTokenStream *)stream
{
    if (![token isWhiteSpaceToken] && ![[token name] isEqualToString:@"Comment"])
    {
        [stream pushToken:token];
    }
}
```

We can now invoke our tokeniser.

```objective-c
CPTokenStream *tokenStream = [tokeniser tokenise:@"5 + (2.0 / 5.0 + 9) * 8"];
```

Parsing
-------

We construct parsers by specifying their grammar.  We can construct a grammar simply using a simple BNF like language.  Note the syntax tag@&lt;NonTerminal&gt; can be read simply as &lt;NonTerminal&gt;, the tag can be used later to quickly extract values from the parsed result:

```objective-c
NSString *expressionGrammar =
    @"Expression ::= term@<Term>   | expr@<Expression> op@<AddOp> term@<Term>;"
    @"Term       ::= fact@<Factor> | fact@<Factor>     op@<MulOp> term@<Term>;"
    @"Factor     ::= num@'Number' | '(' expr@<Expression> ')';"
    @"AddOp      ::= '+' | '-';"
    @"MulOp      ::= '*' | '/';";
NSError *err;
CPGrammar *grammar = [CPGrammar grammarWithStart:@"Expression" backusNaurForm:expressionGrammar error:&err];
if (nil == grammar)
{
    NSLog(@"Error creating grammar:");
    NSLog(@"%@", err);
}
else
{
    CPParser *parser = [CPLALR1Parser parserWithGrammar:grammar];
    [parser setDelegate:self];
    ...
}
```

When a rule is matched by the parser, the `initWithSyntaxTree:` method will be called on a new instance of the apropriate class.  If no such class exists the parser delegate's `parser:didProduceSyntaxTree:` method is called.  To deal with this cleanly, we implement 3 classes: Expression; Term; and Factor.  AddOp and MulOp non-terminals are dealt with by the parser delegate.  Here we see the initWithSyntaxTree: method for the Expression class, these methods are similar for Term and Factor:
    
```objective-c
- (id)initWithSyntaxTree:(CPSyntaxTree *)syntaxTree
{
    self = [self init];
    
    if (nil != self)
    {
        Term       *t = [syntaxTree valueForTag:@"term"];
        Expression *e = [syntaxTree valueForTag:@"expr"];
        
        if (nil == e)
        {
            [self setValue:[t value]];
        }
        else if ([[syntaxTree valueForTag:@"op"] isEqualToString:@"+"])
        {
            [self setValue:[e value] + [t value]];
        }
        else
        {
            [self setValue:[e value] - [t value]];
        }
    }
    
    return self;
}
```

We must also implement the delegate's method for dealing with AddOps and MulOps:

```objective-c
- (id)parser:(CPParser *)parser didProduceSyntaxTree:(CPSyntaxTree *)syntaxTree
{
    return [(CPKeywordToken *)[syntaxTree childAtIndex:0] keyword];
}
```

We can now parse the token stream we produced earlier:

```objective-c
NSLog(@"%f", [(Expression *)[parser parse:tokenStream] value]);
```

Which outputs:

    80.2

Best Practices
--------------

CoreParse offers three types of parser - SLR, LR(1) and LALR(1):
* SLR parsers cover the smallest set of languages, and are faster to generate than LALR(1) parsers.
* LR(1) parsers consume a lot of RAM, and are slow, but cover the largest set of languages.
* LALR(1) parsers are as fast as SLR parsers to run, but slower to generate, they cover almost as many languages as LR(1) parsers.

It is recommended that you start with an SLR parser (unless you know better), and when a parser cannot be generated for your grammar, move onto an LALR(1) parser.  LR(1) parsers are not really recommended at all, though may be useful in extreme circumstances.

It is recommended that if you have a significant grammar that requires an LALR(1) parser, you should use NSKeyedArchiving to archive the parser to a file.  You should then read this file, and unarchive it when your application runs to save generating the parser every time it runs, as parser generation can take some time.

Swift Grammar DSL
=================

CoreParse includes a type-safe Swift DSL for defining grammars. This provides compile-time checking of your grammar rules and automatic BNF generation.

Basic Usage
-----------

Define your AST types by conforming to `CPRule` (for non-terminals) or `CPToken` (for terminals):

```swift
struct Call: CPRule {
    static let name = "call"
    init() {}
}

struct CallSequence: CPRule {
    static let name = "callsequence"
    let calls: [Call]
    init() { calls = [] }
    init(calls: [Call]) { self.calls = calls }
}
```

Build your grammar using the `CPGrammarBuilder` type:

```swift
let processor = CPGrammarProcessor()
let builder = CPGrammarBuilder(processor: processor)

// Single call becomes a sequence
builder.add(Call()) { call in
    CallSequence(calls: [call])
}

// Sequence ; call becomes extended sequence
builder.add(CallSequence(), ";", Call()) { seq, _, call in
    CallSequence(calls: seq.calls + [call])
}

// Get the BNF string for use with CoreParse
let bnf = processor.backusNaurForm
// "0 <callsequence> ::= <call>\n1 <callsequence> ::= <callsequence> ';' <call>\n"
```

Optional Groups, Repetition
---------------------------

The DSL supports optional groups, zero-or-more, and one-or-more repetition:

```swift
// Optional group: (A B C)?
builder.add(Call(), "?", opt(Expr(), ":", Expr())) { call, _, optMatch in
    // optMatch is CPOptionalMatch3<Expr, CPLit, Expr>
    if let (thenExpr, _, elseExpr) = optMatch.values {
        return ConditionalCall(base: call, then: thenExpr, else: elseExpr)
    }
    return ConditionalCall(base: call, then: nil, else: nil)
}

// Zero-or-more: (A)*
builder.add(many(Call())) { matches in
    // matches is CPManyMatch1<Call>
    CallSequence(calls: matches.elements)
}

// One-or-more: (A)+
builder.add(some(Call())) { matches in
    // matches is CPSomeMatch1<Call>
    CallSequence(calls: matches.elements)
}
```

The `opt()`, `many()`, and `some()` functions support 1-4 arguments:

```swift
opt(A())                    // CPOptionalGroup1 -> CPOptionalMatch1
opt(A(), B())               // CPOptionalGroup2 -> CPOptionalMatch2
opt(A(), B(), C())          // CPOptionalGroup3 -> CPOptionalMatch3
opt(A(), B(), C(), D())     // CPOptionalGroup4 -> CPOptionalMatch4
```

Match Types
-----------

**CPOptionalMatch1-4**: Contains an optional value/tuple.
- `.value` (for Match1) or `.values` (for Match2-4): The matched value(s) or nil
- `.map { ... }`: Transform the value if present

**CPManyMatch1-4**: Contains an array of matched elements.
- `.elements`: Array of matched values/tuples
- `.isEmpty`, `.count`: Check size

**CPSomeMatch1-4**: Contains a non-empty array of matched elements.
- `.elements`: Array of matched values/tuples
- `.first`: The first matched element
- `.rest`: Remaining elements after the first
- `.count`: Number of elements

Future: Upgrading to macOS 14+ (Parameter Packs)
------------------------------------------------

The fixed-arity types (`CPOptionalMatch1`, `CPMany2`, etc.) exist for compatibility with macOS 12-13. When the deployment target is raised to macOS 14.0+, you can simplify by using the parameter pack versions which handle any arity automatically.

**To upgrade when deployment target >= macOS 14.0:**

1. Delete `CPGrammarFixedArity.swift` entirely (it contains all the fixed-arity types)

2. In `CPGrammar.swift`, remove the `@available(macOS 14.0, *)` annotations from:
   - `CPOptionalMatch`, `CPOptionalGroup`, `opt()`
   - `CPManyMatch`, `CPSomeMatch`, `CPMany`, `CPSome`, `many()`, `some()`
   - Their extensions and the `CPGrammarBuilder` parameter pack add method

3. Update any code using fixed-arity types:
   - `CPOptionalMatch1<T>` -> `CPOptionalMatch<T>`
   - `CPOptionalMatch2<A, B>` -> `CPOptionalMatch<A, B>`
   - `CPManyMatch1<T>` -> `CPManyMatch<T>`
   - etc.

4. Note that `CPOptionalMatch1.value` becomes `CPOptionalMatch.values` (tuple)

The parameter pack versions use Swift's variadic generics (`<each T>`) and provide identical functionality with cleaner code.

Built-in Token Types
--------------------

The Swift DSL provides wrapper types for CoreParse's built-in Obj-C tokens:

| Swift Type | Obj-C Token | BNF Name | Properties |
|------------|-------------|----------|------------|
| `CPNumber` | `CPNumberToken` | `'Number'` | `.value: NSNumber` |
| `CPIdentifier` | `CPIdentifierToken` | `'Identifier'` | `.identifier: String` |
| `CPQuoted` | `CPQuotedToken` | Custom (e.g., `'String'`) | `.content`, `.quoteType`, `.tokenName` |
| `CPLit` | `CPKeywordToken` / String | Literal (e.g., `'+'`) | `.value: String` |

### Using Built-in Token Types

```swift
let processor = CPGrammarProcessor()
let builder = CPGrammarBuilder(processor: processor)

// Match numbers
builder.add(CPNumber()) { num in
    NumberExpr(value: num.value.doubleValue)
}

// Match identifiers
builder.add(CPIdentifier()) { id in
    VariableExpr(name: id.identifier)
}

// Match quoted strings (tokenName must match recognizer's name)
builder.add(CPQuoted(tokenName: "String")) { str in
    StringExpr(value: str.content)
}

// Combine them: identifier = number
builder.add(CPIdentifier(), "=", CPNumber()) { id, _, num in
    Assignment(variable: id.identifier, value: num.value)
}
```

### Configuring the Tokenizer

The Swift DSL types work with CoreParse's Obj-C tokenizer. You must configure the tokenizer with recognizers that produce the corresponding tokens:

```swift
let tokeniser = CPTokeniser()

// For CPNumber - produces CPNumberToken with name "Number"
tokeniser.addTokenRecogniser(CPNumberRecogniser.numberRecogniser())

// For CPIdentifier - produces CPIdentifierToken with name "Identifier"
tokeniser.addTokenRecogniser(CPIdentifierRecogniser.identifierRecogniser())

// For CPQuoted - produces CPQuotedToken with custom name
// The "name" parameter MUST match CPQuoted(tokenName:) in your grammar
tokeniser.addTokenRecogniser(
    CPQuotedRecogniser(
        startQuote: "\"",
        endQuote: "\"",
        escapeSequence: "\\",
        maximumLength: NSNotFound,
        name: "String"  // <-- This must match CPQuoted(tokenName: "String")
    )
)

// For string literals like "=" or "+" - produces CPKeywordToken
tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "="))

// Whitespace (typically filtered out via delegate)
tokeniser.addTokenRecogniser(CPWhiteSpaceRecogniser.whiteSpaceRecogniser())
```

Custom Token Types
------------------

You can create custom Swift token wrappers for use with custom Obj-C recognizers by conforming to `CPObjCTokenConvertible`.

### The CPObjCTokenConvertible Protocol

```swift
public protocol CPObjCTokenConvertible {
    /// Attempts to create an instance from an Obj-C token value.
    init?(objcValue: Any)
}
```

### Creating a Custom Token Wrapper

```swift
// 1. Define your Swift token type
struct RegexToken: CPToken, CPObjCTokenConvertible {
    static let name = "Regex"  // Must match your recognizer's token name

    let pattern: String
    let flags: String

    init() {
        self.pattern = ""
        self.flags = ""
    }

    init(pattern: String, flags: String) {
        self.pattern = pattern
        self.flags = flags
    }

    // 2. Implement conversion from your Obj-C token type
    init?(objcValue: Any) {
        // Check for your specific Obj-C token type
        guard let regexToken = objcValue as? MyRegexToken else {
            return nil
        }
        self.pattern = regexToken.pattern
        self.flags = regexToken.flags
    }
}

// 3. Use it in grammar rules
builder.add(RegexToken()) { regex in
    RegexExpr(pattern: regex.pattern, flags: regex.flags)
}
```

### Custom Recognizer Example

If your custom recognizer produces a dictionary or other non-CPToken type:

```swift
struct JsonLiteralToken: CPToken, CPObjCTokenConvertible {
    static let name = "JsonLiteral"
    let jsonValue: Any

    init() { self.jsonValue = NSNull() }

    init?(objcValue: Any) {
        // Handle whatever your recognizer produces
        guard let dict = objcValue as? NSDictionary,
              let type = dict["type"] as? String,
              type == "json" else {
            return nil
        }
        self.jsonValue = dict["value"] ?? NSNull()
    }
}
```

Complete Example: Expression Parser
-----------------------------------

Here's a complete example showing tokenizer and grammar integration for a simple expression language:

```swift
import CoreParse

// MARK: - AST Types

struct NumberExpr: CPRule {
    static let name = "number_expr"
    let value: Double
    init() { value = 0 }
    init(_ value: Double) { self.value = value }
}

struct BinaryExpr: CPRule {
    static let name = "binary_expr"
    let left: any CPRule
    let op: String
    let right: any CPRule
    init() { left = NumberExpr(); op = ""; right = NumberExpr() }
    init(left: any CPRule, op: String, right: any CPRule) {
        self.left = left; self.op = op; self.right = right
    }
}

struct Expr: CPRule {
    static let name = "expr"
    let inner: any CPRule
    init() { inner = NumberExpr() }
    init(_ inner: any CPRule) { self.inner = inner }
}

// MARK: - Tokenizer Setup

func createTokeniser() -> CPTokeniser {
    let tokeniser = CPTokeniser()

    // Numbers: 42, 3.14, -7
    tokeniser.addTokenRecogniser(CPNumberRecogniser.numberRecogniser())

    // Operators
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "+"))
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "-"))
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "*"))
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "/"))
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: "("))
    tokeniser.addTokenRecogniser(CPKeywordRecogniser(keyword: ")"))

    // Whitespace (will be filtered)
    tokeniser.addTokenRecogniser(CPWhiteSpaceRecogniser.whiteSpaceRecogniser())

    return tokeniser
}

// MARK: - Grammar Setup

func createGrammar() -> (CPGrammarProcessor, CPGrammarBuilder) {
    let processor = CPGrammarProcessor()
    let builder = CPGrammarBuilder(processor: processor)

    // expr ::= 'Number'
    builder.add(CPNumber()) { num in
        Expr(NumberExpr(num.value.doubleValue))
    }

    // expr ::= expr '+' expr
    builder.add(Expr(), "+", Expr()) { left, op, right in
        Expr(BinaryExpr(left: left.inner, op: op.value, right: right.inner))
    }

    // expr ::= expr '*' expr
    builder.add(Expr(), "*", Expr()) { left, op, right in
        Expr(BinaryExpr(left: left.inner, op: op.value, right: right.inner))
    }

    // expr ::= '(' expr ')'
    builder.add("(", Expr(), ")") { _, inner, _ in
        inner
    }

    return (processor, builder)
}

// MARK: - Parsing

class TokeniserDelegate: NSObject, CPTokeniserDelegate {
    func tokeniser(_ tokeniser: CPTokeniser, shouldConsumeToken token: CPToken) -> Bool {
        return true
    }

    func tokeniser(_ tokeniser: CPTokeniser, requestsToken token: CPToken, pushedOnto stream: CPTokenStream) {
        // Filter out whitespace
        if !token.isWhiteSpaceToken() {
            stream.pushToken(token)
        }
    }
}

func parse(_ input: String) -> Expr? {
    let tokeniser = createTokeniser()
    let delegate = TokeniserDelegate()
    tokeniser.delegate = delegate

    let (processor, _) = createGrammar()

    // Create Obj-C grammar from the BNF (no name collision with CPGrammarBuilder!)
    guard let bnf = processor.backusNaurForm,
          let grammar = CPGrammar(start: "expr", backusNaurForm: bnf, error: nil) else {
        return nil
    }
    let parser = CPLALR1Parser(grammar: grammar)

    let tokens = tokeniser.tokenise(input)
    guard let result = parser.parse(tokens) as? CPBox else { return nil }

    return result.unbox(as: Expr.self)
}

// Usage
if let result = parse("2 + 3 * 4") {
    print(result)  // Expr containing the AST
}
```

This example demonstrates:
- Using `CPNumber` to match numeric tokens
- Using string literals (`"+"`, `"*"`, etc.) for operators
- Configuring the tokenizer with appropriate recognizers
- Filtering whitespace via the tokenizer delegate
- Building an AST from the parsed result
