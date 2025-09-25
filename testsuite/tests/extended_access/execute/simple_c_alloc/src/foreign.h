#ifndef FOREIGN_H_
#define FOREIGN_H_

typedef struct {
    void *data;
    int low, high;
} Some_Ext_Access;

Some_Ext_Access alloc_1d_ext_access(int low, int high);
void free_1d_ext_access(Some_Ext_Access acc);

#endif // FOREIGN_H_
