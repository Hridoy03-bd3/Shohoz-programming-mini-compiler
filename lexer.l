%{
#include "parser.tab.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int yylineno = 1;

#ifdef _WIN32
#ifndef strdup
#define strdup _strdup
#endif
#endif
%}

digit   [0-9]
id      [a-zA-Z_][a-zA-Z0-9_]*
strlit  \"([^\\\"]|\\.)*\"

%%

"num"           { return NUM; }
"decimal"       { return DECIMAL; }
"text"          { return TEXT; }
"show"          { return SHOW; }
"take"          { return TAKE; }
"when"          { return WHEN; }
"otherwise"     { return OTHERWISE; }
"loop"          { return LOOP; }
"begin"         { return BEGIN_T; }
"end"           { return END_T; }

"gt"            { return GT; }
"lt"            { return LT; }
"is"            { return IS; }

"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MULT; }
"/"             { return DIV; }

";"             { return SEMICOLON; }
"="             { return ASSIGN; }
"("             { return LPAREN; }
")"             { return RPAREN; }

"--".* { /* comment - ignore */ }
[ \t\r]+        { /* whitespace - ignore */ }
\n              { yylineno++; }

{digit}+        { yylval.ival = atoi(yytext); return NUMBER; }

{strlit}        {
                    char *s = strdup(yytext);
                    // Remove quotes
                    s[strlen(s)-1] = '\0';
                    memmove(s, s+1, strlen(s));
                    yylval.sval = s;
                    return STRING_LITERAL;
                }

{id}            { yylval.sval = strdup(yytext); return ID; }

.               { printf("Error: Unknown character line %d: %s\n", yylineno, yytext); }

%%

int yywrap() { return 1; }