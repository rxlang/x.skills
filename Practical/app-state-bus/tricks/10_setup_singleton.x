# 10 三个文件共享同一份组件缓存，force_update 也不会重跑 setup
import setup_bus
import setup_a
import setup_b

setup_bus.app.force_update()
print("最终 calls:", setup_bus.calls[0])
print("管道取树宽:", setup_bus.app.tree |> _.tags() |> len)
