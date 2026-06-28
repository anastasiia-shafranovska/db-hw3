## Bonus Task 2 — Theory Questions  
**1 point**

Create a file named `answers.md` and answer the following questions:

1. What is the difference between a function and a procedure in PostgreSQL?
2. Can a trigger be executed manually? Why or why not?
3. What are the advantages and disadvantages of storing business logic inside the database?

Each answer should be concise: **2–5 sentences**.

---

1) Функція навідмину від процедура має завжди повертати якесь значеня. Фунція -- це більше про математичні дії, а процедура робить серію дій, також може щось віксувати та робити  відкат, чого не може функція

2) Ми не можемо викликати тригкер вручну, бо йому потрібен бекграунд для того щоб зробити дію. Залежно від сценарію, що його викликав, будуть вибрані наступні дії та спричинений результат. Максимум, це можна дати дані, які б підходили до одного з сценаріїв та потім виклати тригер

3) З плюсів це те, що: база обчислює сама та повертає лише результат, гарна цілісність через обмеження та легше писати код на основі бд
З мінусів: якщо великий трафік користувачів, то бд впаде, бо зазвичай вона лише 1, також складно працювати в команді, бо майже все в зберігається в системній пам'яті.




## Bonus Task 3 — Query Analysis  
**1 point**

Use:

```sql
EXPLAIN ANALYZE
```
on a query that retrieves all products from one order.
Example query:

```sql
explain analyze
select
    oi.order_id,
    p.product_name,
    oi.quantity,
    oi.price,
    oi.quantity * oi.price as item_total
from order_items oi
join products p on oi.product_id = p.product_id
where oi.order_id = 1;
```
Submit:

- the execution plan;
- a short explanation of how PostgreSQL executes the query;
- identification of whether PostgreSQL uses a Sequential Scan, Index Scan, Hash Join, Nested Loop, or another operation.


The explanation should be **3–5 sentences**.


"Hash Join  (cost=27.09..41.32 rows=7 width=274) (actual time=0.037..0.039 rows=2.00 loops=1)"
"  Hash Cond: (p.product_id = oi.product_id)"
"  Buffers: shared hit=2"
"  ->  Seq Scan on products p  (cost=0.00..13.00 rows=300 width=222) (actual time=0.011..0.011 rows=2.00 loops=1)"
"        Buffers: shared hit=1"
"  ->  Hash  (cost=27.00..27.00 rows=7 width=28) (actual time=0.011..0.011 rows=2.00 loops=1)"
"        Buckets: 1024  Batches: 1  Memory Usage: 9kB"
"        Buffers: shared hit=1"
"        ->  Seq Scan on order_items oi  (cost=0.00..27.00 rows=7 width=28) (actual time=0.008..0.008 rows=2.00 loops=1)"

2. PostgreSQL використовує Sequential Scan, Hash Join та Hash

3. Спочатку виконується  сканування бд, а саме таблиці products, потвм будує умовну словник product_id. Потім сканує вже таблицю order_items та відбирає лише ті записи, що підходять до умови oi.order_id = 1. Як результат, за допомогою Hash Join об'єднує таблицю й словник, підраховує та виводить результат

