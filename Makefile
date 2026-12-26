# x.skills — 标准 xlang 项目
# 默认走 x.json scripts（xen skills ...），可选编译全局注册指令 .so（xen cmd register）
CXX ?= g++
CMD_SO := build/xskills.so

.PHONY: all cmd register help check

all: help

help:
	@echo "x.skills — 面向 AI 的 x-lang docs skills"
	@echo "  xen skills help        # CLI 帮助"
	@echo "  xen skills list        # 列出 skills / example / Practical"
	@echo "  xen skills search <kw> # 全局搜索"
	@echo "  xen skills check       # 校验文档引用的示例路径"
	@echo "  make register          # 编译并用 xen cmd 注册为全局指令"

$(CMD_SO): src/cmd/xskills_cmd.cpp
	@mkdir -p build
	$(CXX) -O2 -std=c++17 -shared -fPIC $< -o $@

cmd: $(CMD_SO)

register: $(CMD_SO)
	xen cmd register skills "$(CURDIR)/$(CMD_SO)" "x.skills 全局搜索与文档导航"
	@echo "注册完成：现在任意目录可用 xen skills ...（若在其他目录，设置 XSKILLS_HOME 指向本仓库）"

check:
	xen skills check
