//
//  CPGrammarProcessor.h
//  CoreParse
//
//  Created by George Nachman on 5/21/18.
//

#import <Foundation/Foundation.h>
#import "CPSyntaxTree.h"

// Associates production rules with syntax tree transforms. Combines production
// rules to make numbered BNF. Offers an interface to run a transform block for
// a syntax tree, whose tag gives the index of the rule.
@interface CPGrammarProcessor : NSObject

// Concatenated rules with each prefixed by a unique number.
@property (nonatomic, readonly) NSString *backusNaurForm;

typedef id (^CPGrammarProcessorSyntaxTreeTransformBlock)(CPSyntaxTree *);

- (void)addProductionRule:(NSString *)bnf
            treeTransform:(CPGrammarProcessorSyntaxTreeTransformBlock)transform;

// Calls the block for the rule that matched the root of this tree and returns
// its value.
- (id)transformSyntaxTree:(CPSyntaxTree *)syntaxTree;

@end
