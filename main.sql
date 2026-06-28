create table customers (
    customer_id serial primary key,
    full_name varchar(100) not null,
    email varchar(100) unique not null,
    balance numeric(10,2) default 0
);

create table products (
    product_id serial primary key,
    product_name varchar(100) not null,
    price numeric(10,2) not null,
    stock_quantity int not null
);

create table orders (
    order_id serial primary key,
    customer_id int references customers(customer_id),
    order_date timestamp default current_timestamp,
    total_amount numeric(10,2) default 0
);

create table order_items (
    order_item_id serial primary key,
    order_id int references orders(order_id),
    product_id int references products(product_id),
    quantity int not null,
    price numeric(10,2) not null
);

create table order_log (
    log_id serial primary key,
    order_id int,
    customer_id int,
    action varchar(50),
    log_date timestamp default current_timestamp
);


-----------------------

create or replace function calculate_order_total(id_ord int)
returns numeric(10,2) as $$
declare
    finalsum numeric(10,2);
begin
    select coalesce(sum(quantity * price), 0)
    into finalsum
    from order_items
    where order_id = id_ord;
    
    return finalsum;
END;
$$ language plpgsql;





create or replace procedure create_order(id_cust int)
as $$
begin
    if not exists (select 1 from customers where customer_id = id_cust) then
        raise exception 'Customer with id % does not exist!', id_cust;
    end if;

    insert into orders (customer_id, total_amount, order_date)
    values (id_cust, 0.00, current_timestamp);
end;
$$ language plpgsql;



create or replace procedure add_product_to_order(
    id_ord int,
    id_prod int,
    quantity int)
as $$
declare
    vactual_price numeric(10,2);
    vstock_quantity int;
begin
    if quantity <= 0 then
        raise exception 'Quantity must be biggerr than 0!';
    end if;

    if not exists (select 1 from orders where order_id = id_ord) then
        raise exception 'Order % does not exist!', id_ord;
    end if;
    
    select price, stock_quantity 
    into vactual_price, vstock_quantity
    from products 
    where product_id = id_prod;

    if vactual_price is null then
        raise exception 'There is no product with id %', id_prod;
    end if;

    if vstock_quantity < quantity then
        raise exception 'We have not enought items sn stock';
    end if;

    insert into order_items (order_id, product_id, quantity, price)
    values (id_ord, id_prod, quantity, vactual_price);

    update products
    set stock_quantity = stock_quantity - quantity
    where product_id = id_prod;
end;
$$ language plpgsql;



create or replace function trig_upd_ord()
returns trigger as $$
declare
    current_order_id int;
begin
    if tg_op = 'DELETE' then
        current_order_id := old.order_id;
    else
        current_order_id := new.order_id;
    end if;

    update orders
    set total_amount = calculate_order_total(current_order_id)
    where order_id = current_order_id;

    return null;
end;
$$ language plpgsql;

create or replace trigger trig_ordit_ch
after insert or update or delete on order_items
for each row
execute function trig_upd_ord();


create or replace function trig_log_ord()
returns trigger as $$
begin
    insert into order_log (order_id, customer_id, action, log_date)
    values (new.order_id, new.customer_id, 'new order is registered', current_timestamp);
    return new;
end;
$$ language plpgsql;

create or replace trigger trig_orders_audit
after insert on orders
for each row
execute function trig_log_ord();



do $$
begin
    insert into customers (full_name, email, balance) values ('Maria Karnauh', 'mariakar@gmail.com', 2000.00);
    insert into products (product_name, price, stock_quantity) values ('MacBook Air M3', 1200.00, 15), ('iPhone 15 Pro', 999.00, 8);
 
    call create_order(1);
    call add_product_to_order(1, 1, 1); 
    call add_product_to_order(1, 2, 1); 

    begin
        call add_product_to_order(1, 1, -1);
    exception when others then
        raise notice '%', sqlerrm;
    end;
end $$;

select * from customers;
select * from products;
select * from orders;
select * from order_items;
select * from order_log;