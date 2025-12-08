/* lexer.l */
%option noyywrap
%option yylineno

%{
    #include "parser.tab.h"
    #include <string.h>
    #include <stdlib.h>
    void yyerror(char *s);
%}

/* Definitions */
DIGIT       [0-9]
ID          [a-zA-Z][a-zA-Z0-9_]*
STRING      \"[^\"]*\"

%%

"--".* { /* Ignore comments */ }
[ \t\n]     { /* Ignore whitespace */ }

"num"       { return TYPE_NUM; }
"text"      { return TYPE_TEXT; }
"show"      { return SHOW; }
"take"      { return TAKE; }
"when"      { return WHEN; }
"otherwise" { return OTHERWISE; }
"loop"      { return LOOP; }
"begin"     { return BLOCK_BEGIN; }
"end"       { return BLOCK_END; }

"is"        { return IS; }
"gt"        { return GT; }
"lt"        { return LT; }

{DIGIT}+    { yylval.ival = atoi(yytext); return INT_VAL; }
{STRING}    { yylval.sval = strdup(yytext); return STRING_VAL; }
{ID}        { yylval.sval = strdup(yytext); return IDENTIFIER; }

"+"         { return PLUS; }
"-"         { return MINUS; }
"*"         { return MULT; }
"/"         { return DIV; }
"="         { return ASSIGN; }
"("         { return LPAREN; }
")"         { return RPAREN; }
";"         { return SEMI; }
","         { return COMMA; }

.           { yyerror("Unknown character"); }

%%