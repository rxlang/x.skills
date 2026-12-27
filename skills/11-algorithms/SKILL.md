# 11 算法与数据结构示例

全部示例为可直接 `xen run` 的确定性断言程序：

| 文件 | 内容 |
|---|---|
| [`example/algorithms/01_sorting.x`](../example/algorithms/01_sorting.x) | 快排、归并、计数排序 |
| [`example/algorithms/02_searching.x`](../example/algorithms/02_searching.x) | 二分边界、旋转数组、两数之和 |
| [`example/algorithms/03_graph.x`](../example/algorithms/03_graph.x) | BFS/DFS、拓扑排序、Dijkstra、并查集 |
| [`example/algorithms/04_dynamic_programming.x`](../example/algorithms/04_dynamic_programming.x) | 背包、LCS、编辑距离、爬楼梯 |
| [`example/algorithms/05_strings_algo.x`](../example/algorithms/05_strings_algo.x) | KMP、最长回文、Trie |
| [`example/algorithms/06_number_theory.x`](../example/algorithms/06_number_theory.x) | 素数筛、gcd、快速幂、斐波那契、阶乘 |
| [`example/algorithms/07_data_structures.x`](../example/algorithms/07_data_structures.x) | 栈、堆、LRU |
| [`example/algorithms/08_backtracking.x`](../example/algorithms/08_backtracking.x) | 全排列、子集、N 皇后 |
| [`example/algorithms/09_bit_and_geometry.x`](../example/algorithms/09_bit_and_geometry.x) | 位运算、Andrew 凸包 |
| [`example/algorithms/10_functional.x`](../example/algorithms/10_functional.x) | reduce、柯里化、组合、惰性管道 |
| [`example/algorithms/11_segment_tree.x`](../example/algorithms/11_segment_tree.x) | 线段树区间求和与单点更新 |
| [`example/algorithms/12_union_find.x`](../example/algorithms/12_union_find.x) | 并查集路径压缩 + Kruskal 最小生成树 |
| [`example/algorithms/13_toposort.x`](../example/algorithms/13_toposort.x) | Kahn 拓扑排序与环检测 |

写作约定：复合元素排序要传 `key=`；`go` 是关键字（DFS 内部函数不要叫 `go`）。
