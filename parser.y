/* parser.y */
%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>

    extern int yylex();
    extern int yylineno;
    void yyerror(char *s);

    /* Logic control flag: 1 = Run, 0 = Skip */
    int is_executing = 1; 

    /* Symbol Table */
    struct Symbol {
        char name[50];
        int type; // 1=num, 2=text
        int iVal;
        char *sVal;
    } symTable[100];
    int symCount = 0;

    /* Helper Functions */
    int getIndex(char* name);
    void declareVar(char* name, int type);
    void updateInt(char* name, int val);
    void updateString(char* name, char* val);
    int getInt(char* name);
%}

%union {
    int ival;
    char *sval;
}

%token <ival> INT_VAL
%token <sval> STRING_VAL IDENTIFIER
%token TYPE_NUM TYPE_TEXT SHOW TAKE WHEN OTHERWISE LOOP BLOCK_BEGIN BLOCK_END
%token IS GT LT PLUS MINUS MULT DIV ASSIGN LPAREN RPAREN SEMI COMMA

%type <ival> expression rel_expression

%left PLUS MINUS
%left MULT DIV

%%

program:
    statement_list
    ;

statement_list:
    statement_list statement
    | statement
    ;

statement:
      declaration
    | assignment
    | io_stmt
    | logic_stmt
    ;

/* --- Declaration (Silent) --- */
declaration:
      TYPE_NUM IDENTIFIER SEMI { declareVar($2, 1); }
    | TYPE_TEXT IDENTIFIER SEMI { declareVar($2, 2); }
    ;

/* --- Assignment (Silent) --- */
assignment:
      IDENTIFIER ASSIGN expression SEMI { 
          if(is_executing) updateInt($1, $3); 
      }
    | IDENTIFIER ASSIGN STRING_VAL SEMI { 
          if(is_executing) updateString($1, $3); 
      }
    ;

/* --- I/O (Clean Output) --- */
io_stmt:
      SHOW print_items SEMI { 
          if(is_executing) printf("\n"); 
      }
    | TAKE IDENTIFIER SEMI {
          if(is_executing) {
              int idx = getIndex($2);
              if(idx != -1 && symTable[idx].type == 1) {
                  int val;
                  /* User Friendly Prompt */
                  printf("Input required for '%s': ", $2);
                  scanf("%d", &val);
                  symTable[idx].iVal = val;
              }
          }
      }
    ;

print_items:
      print_el
    | print_items COMMA print_el
    ;

/* Conflict Fix: 'expression' handles both numbers and variables */
print_el:
      STRING_VAL { 
          if(is_executing) {
              char *s = $1; s++; s[strlen(s)-1] = 0; 
              printf("%s", s); 
          }
      }
    | expression { 
          if(is_executing) printf("%d", $1); 
      }
    ;

/* --- Logic (Silent Control) --- */
logic_stmt:
      /* IF Block */
      WHEN LPAREN rel_expression RPAREN 
      { 
          /* If false, simply turn off execution silently */
          if($3 == 0) is_executing = 0; 
      } 
      BLOCK_BEGIN statement_list BLOCK_END 
      { is_executing = 1; }

    /* ELSE Block */
    | OTHERWISE BLOCK_BEGIN statement_list BLOCK_END

    /* WHILE Loop */
    | LOOP LPAREN rel_expression RPAREN BLOCK_BEGIN statement_list BLOCK_END 
    ;

/* --- Math --- */
rel_expression:
      expression GT expression { $$ = $1 > $3; }
    | expression LT expression { $$ = $1 < $3; }
    | expression IS expression { $$ = $1 == $3; }
    ;

expression:
      INT_VAL { $$ = $1; }
    | IDENTIFIER { $$ = getInt($1); }
    | expression PLUS expression { $$ = $1 + $3; }
    | expression MINUS expression { $$ = $1 - $3; }
    | expression MULT expression { $$ = $1 * $3; }
    | expression DIV expression { $$ = $1 / $3; }
    | LPAREN expression RPAREN { $$ = $2; }
    ;

%%

/* C Backend */
int getIndex(char* name) {
    for(int i=0; i<symCount; i++) if(strcmp(symTable[i].name, name)==0) return i;
    return -1;
}
void declareVar(char* name, int type) {
    if(getIndex(name)!=-1) return;
    strcpy(symTable[symCount].name, name);
    symTable[symCount].type = type;
    symTable[symCount].iVal = 0;
    symTable[symCount].sVal = "";
    symCount++;
}
void updateInt(char* name, int val) {
    int idx = getIndex(name);
    if(idx!=-1) symTable[idx].iVal = val;
}
void updateString(char* name, char* val) {
    int idx = getIndex(name);
    if(idx!=-1) symTable[idx].sVal = strdup(val);
}
int getInt(char* name) {
    int idx = getIndex(name);
    if(idx!=-1) return symTable[idx].iVal;
    return 0;
}
void yyerror(char *s) { fprintf(stderr, "Error on Line %d: %s\n", yylineno, s); }
int main() { yyparse(); return 0; }