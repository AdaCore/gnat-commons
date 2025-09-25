#include "foreign.h"
#include <stdlib.h>

void free_4d_ext_access(Some_Ext_Access acc) {
    free(acc.data);
}

Some_Ext_Access alloc_4d_ext_access(int low0, int high0, int low1, int high1, int low2, int high2, int low3, int high3) {
    const int s0 = (high0 - low0 + 1);
    const int s1 = (high1 - low1 + 1);
    const int s2 = (high2 - low2 + 1);
    const int s3 = (high3 - low3 + 1);

    int c = 0;
    int * data = malloc( s0 * s1 * s2 * s3 * sizeof(int));
    for (int i = 0; i < s0; i++) {
      for (int j = 0; j < s1; j++) {
        for (int k = 0; k < s2; k++) {
          for (int l = 0; l < s3; l++) {
              data[i * s0 * s1 * s2 + j * s0 * s1 + k * s0 + l ] = c++;
        }
      }
    }

    }

    Some_Ext_Access test = {
      .data = data,

      .low0 = low0,
      .high0 = high0,
      .low1 = low1,
      .high1 = high1,
      .low2 = low2,
      .high2 = high2,
      .low3 = low3,
      .high3 = high3
};

    return test;
}
