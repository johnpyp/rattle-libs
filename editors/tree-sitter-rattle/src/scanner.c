// Keep the upstream scanner for Rust strings, floats and comments. The only
// extra external token is the text *inside* an AnTT block.
#include "tree_sitter/parser.h"
static bool scan_rust(void *, TSLexer *, const bool *);

#define tree_sitter_rust_external_scanner_create tree_sitter_rattle_external_scanner_create
#define tree_sitter_rust_external_scanner_destroy tree_sitter_rattle_external_scanner_destroy
#define tree_sitter_rust_external_scanner_serialize tree_sitter_rattle_external_scanner_serialize
#define tree_sitter_rust_external_scanner_deserialize tree_sitter_rattle_external_scanner_deserialize
#define tree_sitter_rust_external_scanner_scan scan_rust
#include "../node_modules/tree-sitter-rust/src/scanner.c"

enum { ANTT_CONTENT = ERROR_SENTINEL + 1 };

static bool eat(TSLexer *lexer, int32_t c) {
    if (lexer->lookahead != c) return false;
    advance(lexer);
    return true;
}

// Rattle counts braces outside AnTT's strings, escaped names, byte literals
// and nested comments. A double dash starts a comment only between words.
static bool scan_antt(TSLexer *lexer) {
    unsigned braces = 0, comments = 0;
    bool gap = true, consumed = false;
    lexer->result_symbol = ANTT_CONTENT;
    while (!lexer->eof(lexer)) {
        int32_t c = lexer->lookahead;
        if (!comments && !braces && c == '}') break;
        advance(lexer);
        consumed = true;
        if (comments) {
            if (c == '{' && eat(lexer, '-')) ++comments;
            if (c == '-' && eat(lexer, '}')) --comments;
            continue;
        }
        if (c == '{' && eat(lexer, '-')) {
            ++comments;
        } else if (gap && c == '-' && eat(lexer, '-')) {
            while (!lexer->eof(lexer) && !eat(lexer, '\n')) advance(lexer);
        } else if (c == '"' || c == 0xab) {
            int32_t end = c == '"' ? '"' : 0xbb; // «escaped name»
            while (!lexer->eof(lexer) && !eat(lexer, '\n') && !eat(lexer, end)) {
                if (c == '"' && eat(lexer, '\\') && lexer->eof(lexer)) break;
                advance(lexer);
            }
        } else if (gap && c == 'b' && eat(lexer, '\'')) {
            // b' is also a valid identifier. At the outer edge a } belongs
            // to the byte only if the next character closes the literal.
            if (!braces && lexer->lookahead == '}') {
                lexer->mark_end(lexer);
                advance(lexer);
                if (!eat(lexer, '\'')) return true;
            } else {
                eat(lexer, '\\');
                if (!lexer->eof(lexer)) advance(lexer);
                eat(lexer, '\'');
            }
        } else {
            if (c == '{') ++braces;
            if (c == '}') --braces;
            gap = iswspace(c) || c == '(' || c == ')' || c == '{' || c == '}' ||
                  c == '.' || c == ';' || c == ',' || c == '@' || c == 0x2983 || c == 0x2984;
            continue;
        }
        gap = true;
    }
    lexer->mark_end(lexer);
    return consumed;
}

bool tree_sitter_rattle_external_scanner_scan(void *payload, TSLexer *lexer, const bool *valid) {
    if (valid[ERROR_SENTINEL]) return false;
    if (valid[ANTT_CONTENT]) return scan_antt(lexer);
    return scan_rust(payload, lexer, valid);
}
