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
    actual_price numeric(10,2);
    stock_quantity int;
begin
    if quantity <= 0 then
        raise exception 'Quantity must be biggerr than 0!';
    end if;

    if not exists (select 1 from orders where order_id = id_ord) then
        raise exception 'Order % does not exist!', id_ord;
    end if;
    
    select price, stock_quantity 
    into actual_price, stock_quantity
    from products 
    where product_id = id_prod;

    if actual_price is null then
        raise exception 'There is no product with id %', id_prod;
    end if;

    if stock_quantity < quantity then
        raise exception 'We have not enought items sn stock';
    end if;

    insert into order_items (order_id, product_id, quantity, price)
    values (id_ord, id_prod, quantity, actual_price);

    update products
    set stock_quantity = stock_quantity - quantity
    where product_id = id_prod;
end;
$$ language plpgsql;