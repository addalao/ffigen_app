#include "./test.h"
#include "../log/log.h"

int testFunc()
{
    Log("testFunc2");
    return 10;
}

int testFunc2()
{
    /// 测试卡顿，若在主线程调用，应该会直接卡死才对
    /// 与异步模型无关

    while (true)
    {
    }
    return 20;
}
MyObj *createNewMyObj()
{

    return new MyObj();
}

void removeMyObj(MyObj *value)
{
    delete value;
}

MyObj::MyObj()
{
    Log("构造函数执行");
}

MyObj::~MyObj()
{
    Log("析构函数执行");
}
