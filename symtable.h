

#ifndef SYMTABLE_H
#define SYMTABLE_H


#define TABLE_SIZE 64

#define NAME_MAX 64


typedef struct {
    char  name[NAME_MAX]; 
    double value;         
    int   used;           
} Symbol;


void   sym_init(void);


double sym_get(const char *name, int *found);


int    sym_set(const char *name, double value);


void   sym_print(void);

#endif 
