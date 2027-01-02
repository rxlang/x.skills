import func app.ref
n = ref(1)
print("只导 ref:", n.value)
try:
    print(computed(lambda: n.value + 1))
except Exception as e:
    print("computed 未导入:", type(e).__name__)
def lazy():
    import func app.computed
    return computed(lambda: n.value + 1).value
print("函数内按需导入:", lazy())
