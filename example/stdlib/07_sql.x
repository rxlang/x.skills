# 标准库：sql（内嵌 SQLite 3.49，WAL）
from sql import open as sql_open

db = sql_open(":memory:")
db.exec("create table users(id int, name text)")
db.exec("insert into users values(1, 'Ada')")
db.exec("insert into users values(2, 'Lin')")
rows = db.query("select name from users order by id")
assert len(rows) == 2 and rows[0]["name"] == "Ada"

st = db.prepare("select name from users where id = ?")
st.bind(0, 2)
assert st.step() == True and st.column(0) == "Lin"
st.close()
db.close()
print("07_sql OK")
