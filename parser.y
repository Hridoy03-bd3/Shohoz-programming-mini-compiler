%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);

// Simple symbol table simulation
int last_val = 0;
%}

%union {
    int ival;
    char *sval;
}

%token <ival> NUMBER
%token <sval> STRING_LITERAL ID

%token NUM DECIMAL TEXT SHOW TAKE WHEN OTHERWISE LOOP BEGIN_T END_T
%token GT LT IS SEMICOLON ASSIGN LPAREN RPAREN
%token PLUS MINUS MULT DIV

%left PLUS MINUS
%left MULT DIV

%type <ival> expr

%%

program:
    statements
    ;

statements:
    statement
    | statements statement
    ;

statement:
    declaration
    | assignment
    | print_stmt
    | input_stmt       
    | control_stmt
    ;

declaration:
    type ID SEMICOLON { 
        free($2); 
    }
    ;

type:
    NUM | DECIMAL | TEXT
    ;

assignment:
    ID ASSIGN expr SEMICOLON { 
        last_val = $3;
        free($1); 
    }
    ;

input_stmt:
    TAKE LPAREN ID RPAREN SEMICOLON {
        int val;
        
        // No debug text, just flush and wait for input
        fflush(stdout); 

        // Open console directly to bypass Flex buffering
        FILE *fp = fopen("CON", "r"); 
        if (!fp) fp = fopen("/dev/tty", "r");
        if (!fp) fp = stdin; 

        if (fscanf(fp, "%d", &val) != 1) {
            val = 0;
            int c;
            while ((c = fgetc(fp)) != '\n' && c != EOF);
        }
        
        if (fp != stdin) fclose(fp);

        last_val = val;
        free($3);
    }
    ;

print_stmt:
    SHOW LPAREN expr RPAREN SEMICOLON { 
        printf("%d\n", $3);
    }
    | SHOW LPAREN STRING_LITERAL RPAREN SEMICOLON {
        // Remove quotes from string if needed, or just print
        printf("%s\n", $3);
        free($3);
    }
    ;

control_stmt:
    WHEN LPAREN condition RPAREN BEGIN_T statements END_T
    | LOOP LPAREN condition RPAREN BEGIN_T statements END_T
    ;

condition:
    expr comparator expr
    ;

comparator:
    GT | LT | IS
    ;

expr:
    NUMBER          { $$ = $1; }
    | ID            { $$ = last_val; }
    | expr PLUS expr    { $$ = $1 + $3; }
    | expr MINUS expr   { $$ = $1 - $3; }
    | expr MULT expr    { $$ = $1 * $3; }
    | expr DIV expr     { 
        if ($3 == 0) { yyerror("Divide by zero!"); $$ = 0; }
        else $$ = $1 / $3;
    }
    | LPAREN expr RPAREN { $$ = $2; }
    ;

%%

void yyerror(const char *s) {
    extern int yylineno;
    fprintf(stderr, "Error line %d: %s\n", yylineno, s);
}

int main() {
    yyparse();
    return 0;
}