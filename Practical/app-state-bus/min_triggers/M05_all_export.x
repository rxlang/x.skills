import app
from app import *
print("模块名:", app.__name__)
try:
    print(App)
except Exception as e:
    print("from app import * 拿不到 App:", type(e).__name__)
print("import app 后 app.App:", app.App)
