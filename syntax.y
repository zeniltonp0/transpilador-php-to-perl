%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "syntax.tab.h"

extern FILE *yyin;
extern int yylex(void);
void yyerror(const char *s);
%}

%union {
    char *str;
}

%token<str> PHP_OPEN PHP_CLOSE VARIAVEIS PONTOVIRGULA RECEBE MAIORQUE MENORQUE IGUAL DIFERENTE SENAOSE MAIORIGUAL MENORIGUAL SE SENAO ABREP FECHAP ABREC FECHAC E OU NAO ENQUANTO FUNC RETURN VIRGULA BREAK NUM STR PALAVRAS IMPRIMIR

%type<str> PROGRAMA CODIGOS CODIGO DECLARACAO ATRIBUICAO EXPRESSAO LOOP CONDICAO FECHABLOCO CONDICIONAL CONDICOES FUNCAO SAIDA

%left MAIS MENOS
%left MULTIPLICA DIVIDE
%left MAIORQUE MENORQUE MAIORIGUAL MENORIGUAL DIFERENTE IGUAL E OU
%right NAO

%start PROGRAMA

%%

PROGRAMA : PHP_OPEN CODIGOS PHP_CLOSE {
        
    };

CODIGOS : CODIGOS CODIGO | CODIGO;

CODIGO : DECLARACAO | ATRIBUICAO | LOOP | CONDICIONAL | FECHABLOCO | FUNCAO | SAIDA;


   
FECHABLOCO:
    FECHAC {
        printf("}\n");
    };

/* Saida de dados (Echo) - Requisito do PDF */
SAIDA:
    IMPRIMIR EXPRESSAO PONTOVIRGULA {
        printf("print %s . \"\\n\";\n", $2);
        free($2);
    } | IMPRIMIR STR PONTOVIRGULA {
        printf("print %s . \"\\n\";\n", $2);
        free($2);
    };

DECLARACAO :
    VARIAVEIS PONTOVIRGULA {
        
        printf("my %s;\n", $1);
        free($1);
    };

ATRIBUICAO:
    VARIAVEIS RECEBE EXPRESSAO PONTOVIRGULA{
        printf("%s = %s;\n", $1, $3);
        free($1);
        free($3);
    }| VARIAVEIS RECEBE PALAVRAS ABREP VARIAVEIS FECHAP PONTOVIRGULA{
        // Chamada de funcao simples
        printf("%s = %s(%s);\n", $1, $3, $5);
        free($1);
        free($3);
        free($5);
    }| VARIAVEIS RECEBE PALAVRAS ABREP VARIAVEIS VIRGULA VARIAVEIS FECHAP PONTOVIRGULA{
        
        printf("%s = %s(%s, %s);\n", $1, $3, $5, $7);
        free($1);
        free($3);
        free($5);
    }| VARIAVEIS RECEBE STR PONTOVIRGULA{
        printf("%s = %s;\n", $1, $3);
        free($1);
        free($3);
    };

EXPRESSAO :
      EXPRESSAO MAIS EXPRESSAO {
          $$ = malloc(100);
          snprintf($$, 100, "%s + %s", $1, $3);
          free($1); free($3);
      }| EXPRESSAO MENOS EXPRESSAO {
          $$ = malloc(100);
          snprintf($$, 100, "%s - %s", $1, $3);
          free($1); free($3);
      }| EXPRESSAO MULTIPLICA EXPRESSAO {
          $$ = malloc(100);
          snprintf($$, 100, "%s * %s", $1, $3);
          free($1); free($3);
      }| EXPRESSAO DIVIDE EXPRESSAO {
          $$ = malloc(100);
          snprintf($$, 100, "%s / %s", $1, $3);
          free($1); free($3);
      }| NAO EXPRESSAO {
          $$ = malloc(100);
          snprintf($$, 100, "!%s", $2);
          free($2);
      }| NUM {
          $$ = strdup($1);
      }| VARIAVEIS {
          $$ = strdup($1);
      };

LOOP:
    ENQUANTO ABREP CONDICAO FECHAP ABREC {
        
        printf("while (%s) {\n", $3);
        free($3);
    };

CONDICAO:
      CONDICOES E CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s && %s", $1, $3);
          free($1); free($3);
      }| CONDICOES OU CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s || %s", $1, $3);
          free($1); free($3);
      }| CONDICOES MAIORQUE CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s > %s", $1, $3);
          free($1); free($3);
      }| CONDICOES MENORQUE CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s < %s", $1, $3);
          free($1); free($3);
      } | CONDICOES MAIORIGUAL CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s >= %s", $1, $3);
          free($1); free($3);
      }| CONDICOES MENORIGUAL CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s <= %s", $1, $3);
          free($1); free($3);
      }| CONDICOES IGUAL CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s == %s", $1, $3);
          free($1); free($3);
      }| CONDICOES DIFERENTE CONDICOES {
          $$ = malloc(100);
          snprintf($$, 100, "%s != %s", $1, $3);
          free($1); free($3);
      };

CONDICOES:
    CONDICAO | EXPRESSAO;

CONDICIONAL:
    SE ABREP CONDICAO FECHAP ABREC {
        printf("if (%s) {\n", $3);
        free($3);
    }| FECHAC SENAO ABREC{
        
        printf("} else {\n");
    }| FECHAC SENAOSE ABREP CONDICAO FECHAP ABREC {
        
        printf("} elsif (%s) {\n", $4);
    };

FUNCAO:
    FUNC PALAVRAS ABREP VARIAVEIS FECHAP ABREC {
        
        printf("sub %s {\n\tmy (%s) = @_;\n", $2, $4);
        free($2);
        free($4);
    }| RETURN VARIAVEIS PONTOVIRGULA {
        printf("\treturn %s;\n", $2);
        free($2);
    }| FUNC PALAVRAS ABREP VARIAVEIS VIRGULA VARIAVEIS FECHAP ABREC {
        
        printf("sub %s {\n\tmy (%s, %s) = @_;\n", $2, $4, $6);
        free($2);
        free($4);
        free($6);
    }
%%

int main(int argc, char **argv) {
    if (argc != 2) {
        printf("Modo de uso: ./transpilador arquivo.php\n");
        return 1;
    }

    FILE *arquivo = fopen(argv[1], "r");
    if (!arquivo) {
        printf("Arquivo %s não encontrado!\n", argv[1]);
        return 1;
    }

    
    printf("#!/usr/bin/perl\n");

    yyin = arquivo;
    yyparse();

    fclose(arquivo);
    return 0;
}

void yyerror(const char *s) {
    fprintf(stderr, "Erro de sintaxe: %s\n", s);
}
