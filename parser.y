%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylineno;
int yylex();
void yyerror(const char *s);

/* Very small symbol table */
typedef struct {
    char name[50];
    int value;
} Var;

Var vars[100];
int varcount = 0;

int lookup(char *name) {
    for(int i=0;i<varcount;i++){
        if(strcmp(vars[i].name,name)==0)
            return vars[i].value;
    }
    return 0;
}

void assign(char *name, int v) {
    for(int i=0;i<varcount;i++){
        if(strcmp(vars[i].name,name)==0){
            vars[i].value = v;
            return;
        }
    }
    strcpy(vars[varcount].name,name);
    vars[varcount].value = v;
    varcount++;
}

%}

%union {
    int ival;
    char *sval;
}

/* Token types */
%token <ival> NUMBER
%token <sval> ID STRING_LITERAL
%token NUM DECIMAL TEXT SHOW TAKE WHEN OTHERWISE LOOP BEGIN_T END_T
%token GT LT IS ASSIGN SEMICOLON LPAREN RPAREN

/* Grammar rule types */
%type <ival> expression condition

%%

program:
    program statement
  | statement
  ;

statement:
      declaration
    | assignment
    | print_stmt
    | input_stmt
    | if_stmt
    | while_stmt
  ;

declaration:
    NUM ID SEMICOLON { /* Just accept */ }
  ;

assignment:
    ID ASSIGN expression SEMICOLON { assign($1, $3); }
  ;

print_stmt:
    SHOW expression SEMICOLON  { printf("%d\n", $2); }
  | SHOW STRING_LITERAL SEMICOLON { printf("%s\n", $2); }
  ;

input_stmt:
    TAKE ID SEMICOLON {
        int val;
        scanf("%d",&val);
        assign($2,val);
    }
  ;

if_stmt:
    WHEN LPAREN condition RPAREN BEGIN_T program END_T
    OTHERWISE BEGIN_T program END_T
  ;

while_stmt:
    LOOP LPAREN condition RPAREN BEGIN_T program END_T
  ;

condition:
      expression GT expression { $$ = $1 > $3; }
    | expression LT expression { $$ = $1 < $3; }
    | expression IS expression { $$ = $1 == $3; }
  ;

expression:
      NUMBER { $$ = $1; }
    | ID     { $$ = lookup($1); }
  ;

%%

void yyerror(const char *s) {
    printf("Error (line %d): %s\n", yylineno, s);
}

int main(int argc, char *argv[]) {
    if(argc > 1) {
        FILE *f = fopen(argv[1], "r");
        if(!f) { printf("Cannot open file %s\n", argv[1]); return 1; }
        yyin = f;
    }
    printf("KushtiScript Simple Compiler\n");
    yyparse();
    return 0;
}
