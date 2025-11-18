%{
#include "parser.tab.h"
#include <stdio.h>
#include <stdlib.h>
int yylineno = 1;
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

";"             { return SEMICOLON; }
"="             { return ASSIGN; }
"("             { return LPAREN; }
")"             { return RPAREN; }

"--".*          { /* comment */ }
[ \t\r]+        { }
\n              { yylineno++; }

{digit}+        { yylval.ival = atoi(yytext); return NUMBER; }

{strlit}        {
                    char *s = strdup(yytext);
                    s[strlen(s)-1] = '\0';
                    memmove(s, s+1, strlen(s));
                    yylval.sval = s;
                    return STRING_LITERAL;
                }

{id}            { yylval.sval = strdup(yytext); return ID; }

.               { printf("Unknown character: %s\n", yytext); }

%%

int yywrap() { return 1; }
