%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "symtable.h"

void yyerror(const char *msg);
int  yylex(void);

double last_result = 0.0;

extern int line_number;
%}

%union {
    double  dval;
    char   *sval;
}

%token <dval> NUMBER
%token <sval> ID

%token PLUS MINUS MUL DIV POW MOD
%token EQ PLUSEQ MINUSEQ MULEQ DIVEQ
%token INC DEC
%token LPAREN RPAREN NEWLINE SEMI
%token SIN COS LOG EXP SQRT ABS
%token EQEQ NEQ LT GT LEQ GEQ
%token VARS QUIT

%type <dval> expr stmt

%right EQ PLUSEQ MINUSEQ MULEQ DIVEQ
%left  EQEQ NEQ
%left  LT GT LEQ GEQ
%left  PLUS MINUS
%left  MUL DIV MOD
%right UMINUS UPLUS
%right POW
%left  INC DEC

%%

programme
    : /* vide */
    | programme ligne
    ;

ligne
    : NEWLINE               { }
    | SEMI                  { }
    | stmt NEWLINE          { }
    | stmt SEMI             { }
    | QUIT NEWLINE          { printf("Au revoir!\n"); exit(0); }
    | VARS NEWLINE          { sym_print(); }
    | error NEWLINE         { yyerrok; }
    ;

stmt
    : ID EQ expr
        {
            sym_set($1, $3);
            last_result = $3;
            printf("  %s = %g\n", $1, $3);
            free($1);
            $$ = $3;
        }

    | ID PLUSEQ expr
        {
            int found;
            double old = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else {
                double newval = old + $3;
                sym_set($1, newval);
                last_result = newval;
                printf("  %s = %g\n", $1, newval);
                $$ = newval;
            }
            free($1);
        }

    | ID MINUSEQ expr
        {
            int found;
            double old = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else {
                double newval = old - $3;
                sym_set($1, newval);
                last_result = newval;
                printf("  %s = %g\n", $1, newval);
                $$ = newval;
            }
            free($1);
        }

    | ID MULEQ expr
        {
            int found;
            double old = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else {
                double newval = old * $3;
                sym_set($1, newval);
                last_result = newval;
                printf("  %s = %g\n", $1, newval);
                $$ = newval;
            }
            free($1);
        }

    | ID DIVEQ expr
        {
            int found;
            double old = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else if ($3 == 0) {
                fprintf(stderr, "Erreur: Division par zéro!\n");
                $$ = 0;
            } else {
                double newval = old / $3;
                sym_set($1, newval);
                last_result = newval;
                printf("  %s = %g\n", $1, newval);
                $$ = newval;
            }
            free($1);
        }

    | expr
        {
            last_result = $1;
            sym_set("ans", $1);
            printf("  = %g\n", $1);
            $$ = $1;
        }
    ;

expr
    : expr PLUS  expr       { $$ = $1 + $3; }
    | expr MINUS expr       { $$ = $1 - $3; }
    | expr MUL   expr       { $$ = $1 * $3; }

    | expr DIV   expr
        {
            if ($3 == 0.0) {
                fprintf(stderr, "Erreur ligne %d: Division par zéro!\n",
                        line_number);
                $$ = 0.0;
            } else {
                $$ = $1 / $3;
            }
        }

    | expr MOD   expr
        {
            if ((int)$3 == 0) {
                fprintf(stderr, "Erreur: Modulo par zéro!\n");
                $$ = 0.0;
            } else {
                $$ = fmod($1, $3);
            }
        }

    | expr POW   expr       { $$ = pow($1, $3); }

    | MINUS expr %prec UMINUS   { $$ = -$2; }
    | PLUS  expr %prec UPLUS    { $$ = +$2; }

    | ID INC
        {
            int found;
            double val = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else {
                $$ = val;
                sym_set($1, val + 1);
            }
            free($1);
        }

    | ID DEC
        {
            int found;
            double val = sym_get($1, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $1);
                $$ = 0;
            } else {
                $$ = val;
                sym_set($1, val - 1);
            }
            free($1);
        }

    | INC ID
        {
            int found;
            double val = sym_get($2, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $2);
                $$ = 0;
            } else {
                sym_set($2, val + 1);
                $$ = val + 1;
            }
            free($2);
        }

    | DEC ID
        {
            int found;
            double val = sym_get($2, &found);
            if (!found) {
                fprintf(stderr, "Erreur: Variable '%s' non définie\n", $2);
                $$ = 0;
            } else {
                sym_set($2, val - 1);
                $$ = val - 1;
            }
            free($2);
        }

    | SIN  LPAREN expr RPAREN  { $$ = sin($3);  }
    | COS  LPAREN expr RPAREN  { $$ = cos($3);  }
    | LOG  LPAREN expr RPAREN
        {
            if ($3 <= 0) {
                fprintf(stderr, "Erreur: log() requiert un argument > 0\n");
                $$ = 0;
            } else {
                $$ = log($3);
            }
        }
    | EXP  LPAREN expr RPAREN  { $$ = exp($3);  }
    | SQRT LPAREN expr RPAREN
        {
            if ($3 < 0) {
                fprintf(stderr, "Erreur: sqrt() requiert un argument >= 0\n");
                $$ = 0;
            } else {
                $$ = sqrt($3);
            }
        }
    | ABS  LPAREN expr RPAREN  { $$ = fabs($3); }

    | LPAREN expr RPAREN    { $$ = $2; }

    | NUMBER                { $$ = $1; }

    | ID
        {
            if (strcmp($1, "ans") == 0) {
                $$ = last_result;
            } else {
                int found;
                $$ = sym_get($1, &found);
                if (!found) {
                    fprintf(stderr,
                        "Erreur ligne %d: Variable '%s' non définie (valeur = 0)\n",
                        line_number, $1);
                    $$ = 0.0;
                }
            }
            free($1);
        }
    ;

%%

void yyerror(const char *msg) {
    fprintf(stderr, "Erreur syntaxique (ligne %d): %s\n", line_number, msg);
}

int main(void) {
    sym_init();

    sym_set("pi", 3.14159265358979323846);
    sym_set("e",  2.71828182845904523536);
    sym_set("ans", 0.0);

    printf("╔════════════════════════════════════════╗\n");
    printf("║   Calculatrice Programmable v1.0        ║\n");
    printf("║   Tapez une expression et Entrée        ║\n");
    printf("║   Commandes: vars, quit                 ║\n");
    printf("╚════════════════════════════════════════╝\n");
    printf(">> ");
    fflush(stdout);

    yyparse();

    return 0;
}