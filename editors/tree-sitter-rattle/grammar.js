// Extend the Rust grammar so both plain Rattle and #![dialect(Rust)] keep
// structural nodes for signatures, expressions, macro token trees and patterns.
const rust = require('tree-sitter-rust/grammar');
// A closure body can start with a variable named after a contract clause.
const clauses = ['requires', 'ensures', 'always', 'canceled', 'panics_only_if', 'spec', 'total_if'];

// For a definition the last element is its body, for a signature it is ';'.
function withContracts($, { members }) {
  return seq(...members.slice(0, -1), repeat($.contract_clause), members.at(-1));
}

module.exports = grammar(rust, {
  name: 'rattle',
  externals: ($, rustTokens) => [...rustTokens, $.antt_content],
  conflicts: ($, rustConflicts) => [
    ...rustConflicts,
    [$.foreign_mod_item, $.function_modifiers],
    [$._expression_except_range, $.contract_clause],
  ],

  rules: {
    function_item: withContracts,
    function_signature_item: withContracts,
    async_block: withContracts,
    function_modifiers: ($, rustModifiers) => repeat1(choice(
      rustModifiers.content, 'final', 'asm', 'safe',
    )),
    struct_item: ($, rustStruct) => choice(rustStruct, seq(
      optional($.visibility_modifier), 'struct', field('name', $._type_identifier),
      optional(field('type_parameters', $.type_parameters)), $.where_clause, ';',
    )),
    foreign_mod_item: ($, rustExtern) => seq(optional('unsafe'), rustExtern),
    associated_type: ($, rustType) => seq(optional($.visibility_modifier), rustType),
    // A named impl puts its alias before the where clause and body.
    impl_item: ($, { members }) => seq(
      optional($.visibility_modifier), ...members.slice(0, -2),
      optional(seq('as', field('name', $._type_identifier))), ...members.slice(-2),
    ),
    _reserved_identifier: ($, rustName) => choice(
      rustName, alias(choice('safe', 'asm', 'raw', 'pin'), $.identifier),
    ),
    _expression_except_range: ($, rustExpression) => choice(
      rustExpression, alias(choice(...clauses), $.identifier),
    ),
    type_parameter: ($, rustParam) => choice(
      rustParam, seq('level', field('name', $.identifier)),
    ),
    // Fn<m>(T) and fn<m>(T) bind at the Rust grammar's call precedence.
    function_type: ($, rustFn) => choice(rustFn, prec(15, seq(
      choice(field('trait', $.generic_type), seq('fn', $.type_arguments)),
      field('parameters', $.parameters),
      optional(seq('->', field('return_type', $._type))),
    ))),
    where_clause: ($, rustWhere) => choice(rustWhere, seq(optional(rustWhere), $.logic_level)),
    logic_level: $ => seq('logic', $.identifier),
    where_predicate: ($, rustPredicate) => choice(
      rustPredicate,
      seq($.identifier, '>=', choice(
        $.block, $.integer_literal, seq($.identifier, optional(seq('+', $.integer_literal))),
      )),
      seq(field('left', $.function_type), field('bounds', $.trait_bounds)),
    ),
    reference_type: ($, rustRef) => choice(rustRef, seq(
      '&', optional($.lifetime), 'pin', choice('const', $.mutable_specifier), field('type', $._type),
    )),
    reference_expression: ($, rustRef) => choice(rustRef, prec(rustRef.value, seq(
      '&', 'pin', choice('const', $.mutable_specifier), field('value', $._expression),
    ))),
    self_parameter: ($, rustSelf) => choice(rustSelf, seq('pin', $.self), seq(
      '&', optional($.lifetime), 'pin', choice('const', $.mutable_specifier), $.self,
    )),

    closure_expression: ($, rustClosure) => choice(rustClosure, prec(rustClosure.value, seq(
      optional('async'), optional('move'),
      field('parameters', $.closure_parameters),
      optional(seq('->', field('return_type', $._type))),
      repeat1($.contract_clause),
      field('body', $.block),
    ))),

    // See compiler/syntax/specs/{Lookahead,Grammar/Expressions}.antt.
    contract_clause: $ => seq(
      choice(
        seq('ghost', field('name', $.identifier), ':'),
        seq('for', field('target', $.string_literal)),
        seq(
          choice(...clauses),
          optional('*'), optional(field('name', $.identifier)),
        ),
      ),
      field('condition', $.antt_block),
    ),

    _declaration_statement: ($, rustItem) => choice(rustItem, $.ghost_use, $.ghost_item),
    ghost_use: $ => seq('ghost', $.antt_block, ';'),
    ghost_item: $ => seq(
      optional($.visibility_modifier), 'ghost', field('name', $.identifier),
      optional(seq(':', field('type', $.antt_block))),
      optional(seq('=', field('value', $.antt_block))),
      ';',
    ),

    field_declaration: ($, rustField) => choice(rustField, seq(
      optional($.visibility_modifier), 'ghost', field('name', $._field_identifier),
      ':', field('type', $.antt_block),
    )),

    macro_rule: ($, rustRule) => seq(optional(seq('derive', $.token_tree_pattern)), rustRule),
    // A macro template can contain AnTT operators interleaved with $bindings.
    _non_special_token: ($, rustToken) => choice(rustToken, $.proof_operator),
    proof_operator: _ => /[^\x00-\x7F\s\p{XID_Continue}]+/u,
    macro_invocation: ($, rustCall) => choice(
      rustCall, seq(field('macro', $.proof_macro), $.antt_block),
    ),
    proof_macro: _ => token(seq('prove', /\s*/, '!')),
    antt_block: $ => seq('{', optional($.antt_content), '}'),

    _expression_ending_with_block: ($, rustBlock) => choice(rustBlock, $.do_finally_expression),
    do_finally_expression: $ => seq(
      'do', field('body', $.block), 'finally', field('cleanup', $.block),
    ),
  },
});
