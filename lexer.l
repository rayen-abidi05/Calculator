
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symtable.h"
#include "parser.tab.h"   

DIGIT    [0-9]
LETTER   [a-zA-Z_]
NUMBER   {DIGIT}+("."{DIGIT}+)?([eE][+-]?{DIGIT}+)?
ID       {LETTER}({LETTER}|{DIGIT})*
BLANK    [ \t]+


%%

   
{BLANK}     {  }

   
"#"[^\n]*   {  }

    
"\n"        {
                line_number++;
                return NEWLINE;
            }

   
{NUMBER}    {
                yylval.dval = atof(yytext);
                return NUMBER;
            }

    /* ── Mots-clés : fonctions mathématiques ──
     * IMPORTANT : Les mots-clés AVANT la règle ID !
     * Sinon "sin" serait reconnu comme identifiant. */
"sin"       { return SIN; }
"cos"       { return COS; }
"log"       { return LOG; }
"exp"       { return EXP; }
"sqrt"      { return SQRT; }
"abs"       { return ABS; }

   
"vars"      { return VARS; }   
"quit"      |
"exit"      { return QUIT; }  

   
{ID}        {
                yylval.sval = strdup(yytext); /* strdup alloue + copie */
                return ID;
            }

  
"+="        { return PLUSEQ;  }
"-="        { return MINUSEQ; }
"*="        { return MULEQ;   }
"/="        { return DIVEQ;   }
"++"        { return INC;     }
"--"        { return DEC;     }


"+"         { return PLUS;   }
"-"         { return MINUS;  }
"*"         { return MUL;    }
"/"         { return DIV;    }
"^"         { return POW;    }
"%"         { return MOD;    }

"=="        { return EQEQ; }
"!="        { return NEQ;  }
"<="        { return LEQ;  }
">="        { return GEQ;  }
"<"         { return LT;   }
">"         { return GT;   }


"="         { return EQ;     }
"("         { return LPAREN; }
")"         { return RPAREN; }
";"         { return SEMI;   }   

   
.           {
                fprintf(stderr,
                    "Ligne %d: Caractère inconnu '%s'\n",
                    line_number, yytext);
            }

%%


