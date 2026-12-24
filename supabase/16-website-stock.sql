-- 16-website-stock.sql
-- Lets the BOOSTHAUS website read live stock and selling prices from the app.
-- The website only sees: part code, selling price and stock count for BOOSTHAUS parts.
-- It never sees costs, suppliers, clients, sales or anything from Thebian Oils.
-- Safe to run more than once.

create or replace function public.boosthaus_stock()
returns table (code text, price numeric, stock numeric)
language sql
stable
security definer
set search_path = public
as $$
  select p.code,
         p.retail_bottle as price,
         coalesce(pi.q, 0) + coalesce(a.q, 0) - coalesce(si.q, 0) as stock
  from products p
  left join (select product_id, sum(bottles) q from purchase_items group by product_id) pi
         on pi.product_id = p.id
  left join (select product_id, sum(bottles) q from adjustments group by product_id) a
         on a.product_id = p.id
  left join (
         select x.product_id, sum(x.bottles) q
         from sale_items x
         left join sales s on s.id = x.sale_id
         where coalesce((to_jsonb(s) ->> 'counts_stock')::boolean, true)
         group by x.product_id) si
         on si.product_id = p.id
  where p.brand = 'boosthaus' and p.code is not null;
$$;

revoke all on function public.boosthaus_stock() from public;
grant execute on function public.boosthaus_stock() to anon, authenticated;

-- Check: you should see your 30 BOOSTHAUS parts with their stock.
select * from public.boosthaus_stock() order by code;
