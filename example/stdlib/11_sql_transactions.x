# 标准库：sql（事务、索引、聚合、参数化查询）
from sql import open as sql_open

db = sql_open(":memory:")
db.exec("create table items(id int primary key, cat text, price real)")
db.exec("create index idx_cat on items(cat)")
db.exec("begin")
for i in range(5):
    db.exec(f"insert into items values({i}, 'c{i % 2}', {i * 1.5})")
db.exec("commit")

assert db.query("select count(*) as n from items")[0]["n"] == 5
agg = db.query("select cat, sum(price) as total from items group by cat order by cat")
assert len(agg) == 2

st = db.prepare("select price from items where id = ?")
st.bind(0, 3)
assert st.step() == True and st.column(0) == 4.5
st.close()
db.close()
print("11_sql_transactions OK")
