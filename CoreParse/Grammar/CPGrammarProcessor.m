//
//  CPGrammarProcessor.m
//  CoreParse
//
//  Created by George Nachman on 5/21/18.
//

#import "CPGrammarProcessor.h"

@implementation CPGrammarProcessor {
    NSMutableArray<NSString *> *_rules;
    NSMutableArray<CPGrammarProcessorSyntaxTreeTransformBlock> *_blocks;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _rules = [NSMutableArray array];
        _blocks = [NSMutableArray array];
    }
    return self;
}

- (void)addProductionRule:(NSString *)bnf treeTransform:(CPGrammarProcessorSyntaxTreeTransformBlock)transform {
    NSString *numberedRule = [NSString stringWithFormat:@"%@ %@;", @(_rules.count), bnf];
    [_rules addObject:numberedRule];
    [_blocks addObject:[transform copy]];
}

- (NSString *)backusNaurForm {
    return [_rules componentsJoinedByString:@"\n"];
}

- (id)transformSyntaxTree:(CPSyntaxTree *)syntaxTree {
    NSUInteger tag = [[syntaxTree rule] tag];
    if (tag >= _blocks.count) {
        return nil;
    }
    return _blocks[tag](syntaxTree);
}

@end
