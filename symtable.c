

#include <stdio.h>
#include <string.h>
#include "symtable.h"

static Symbol table[TABLE_SIZE];

void sym_init(void) {
    for (int i = 0; i < TABLE_SIZE; i++) {
        table[i].used  = 0;
        table[i].value = 0.0;
        table[i].name[0] = '\0';
    }
}

double sym_get(const char *name, int *found) {
    for (int i = 0; i < TABLE_SIZE; i++) {
        if (table[i].used && strcmp(table[i].name, name) == 0) {
            if (found) *found = 1;
            return table[i].value;
        }
    }
    
    if (found) *found = 0;
    return 0.0;
}


int sym_set(const char *name, double value) {
    
    for (int i = 0; i < TABLE_SIZE; i++) {
        if (table[i].used && strcmp(table[i].name, name) == 0) {
            table[i].value = value;
            return 1; 
        }
    }

    
    for (int i = 0; i < TABLE_SIZE; i++) {
        if (!table[i].used) {
            strncpy(table[i].name, name, NAME_MAX - 1);
            table[i].name[NAME_MAX - 1] = '\0'; /* Sécurité: null-terminator */
            table[i].value = value;
            table[i].used  = 1;
            return 1; 
        }
    }

    
    fprintf(stderr, "Erreur: Table des symboles pleine !\n");
    return 0;
}


void sym_print(void) {
    int count = 0;
    printf("\n--- Table des Symboles ---\n");
    for (int i = 0; i < TABLE_SIZE; i++) {
        if (table[i].used) {
            printf("  %-16s = %g\n", table[i].name, table[i].value);
            count++;
        }
    }
    if (count == 0) {
        printf("  (vide)\n");
    }
    printf("--------------------------\n");
}
