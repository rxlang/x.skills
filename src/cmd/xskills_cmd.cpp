// xskills_cmd.cpp — 全局注册指令薄壳（xen cmd register skills <so> "..."）
// 只导出 lax_cmd_main：把参数原样转发给 x.skills 的 xlang CLI（src/xskills.x）。
// 主体逻辑 100% 在 xlang 中；这里不含任何业务代码，也不依赖宿主符号。
#include <cstdlib>
#include <string>
#include <unistd.h>

static std::string find_repo() {
    // 1) 环境变量显式指定
    const char* env = getenv("XSKILLS_HOME");
    if (env && *env) return std::string(env);
    // 2) 当前目录就是 x.skills 仓库
    if (access("x.json", F_OK) == 0 && access("skills", F_OK) == 0) return ".";
    // 3) 从本 .so 所在路径（~/.x/cmds/xskills.so）反推？找不到时退回当前目录
    return ".";
}

extern "C" int lax_cmd_main(void* /*vm*/, int argc, const char** argv) {
    std::string repo = find_repo();
    std::string cmd = "xen run '" + repo + "/src/xskills.x'";
    for (int i = 1; i < argc; i++) {
        // 透传参数；简单转义单引号
        std::string a = argv[i];
        std::string esc;
        for (char c : a) { if (c == '\'') esc += "'\\''"; else esc += c; }
        cmd += " '" + esc + "'";
    }
    int rc = system(cmd.c_str());
    return rc == 0 ? 0 : 1;
}
