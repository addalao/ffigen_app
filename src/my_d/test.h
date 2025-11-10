#pragma once
#include "../tag/tag.h"

EXTERN_C
typedef struct MyObj MyObj;
int testFunc();
int testFunc2();
MyObj *createNewMyObj();
void removeMyObj(MyObj *value);
EXTERN_C_END

#ifdef __cplusplus
class MyObj
{
public:
    MyObj();
    ~MyObj();
};
#endif