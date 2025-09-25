#ifndef FOREIGN_H_
#define FOREIGN_H_

typedef struct {
    void *data;
    int low0, high0;
    int low1, high1;
    int low2, high2;
    int low3, high3;

} Some_Ext_Access;

Some_Ext_Access alloc_4d_ext_access(int low0, int high0, int low1, int high1, int low2, int high2, int low3, int high3);
void free_4d_ext_access(Some_Ext_Access acc);

#endif // FOREIGN_H_
