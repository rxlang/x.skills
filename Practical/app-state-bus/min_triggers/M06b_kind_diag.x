try:
    import class app.ref
except Exception as e:
    print("kind 不匹配:", str(e)[:70])
try:
    import class app.VueApp
except Exception as e:
    print("真实类名不可引用:", str(e)[:70])
