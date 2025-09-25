#include "foreign.h"
#include <stdlib.h>

void free_1d_ext_access(Some_Ext_Access acc) {
    free(acc.data);
}

Some_Ext_Access alloc_1d_ext_access(int low, int high) {
    int size = (high - low + 1);
    int *data = malloc( size * sizeof(int));
    int i = 0;
    for (i = 0; i < size; i++)
        data[i] = i+low;

    Some_Ext_Access test = {.data = data, .low = low, .high = high};

    return test;
}
