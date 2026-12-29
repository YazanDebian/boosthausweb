-- 22-website-parts.sql
-- Lets the BOOSTHAUS website follow your parts in the app: new parts, photos, prices, discounts and hidden parts.
-- The website only sees, for BOOSTHAUS parts that are not hidden: code, name, engine, photo, selling price and discount.
-- It never sees costs, suppliers, stock, clients, sales or anything from Thebian Oils.
-- It changes nothing in your data. Safe to run more than once.

create or replace function public.boosthaus_parts()
returns table (code text, name text, engine text, photo text, price numeric, sale numeric, until text, discounts boolean)
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(nullif(p.code, ''), p.id::text), p.name::text, p.category::text, j ->> 'photo', b.price,
         case when nullif(j ->> 'discount_until', '')::date < (now() at time zone 'Asia/Beirut')::date then null
              when nullif(j ->> 'discount_price', '')::numeric > 0 then round((j ->> 'discount_price')::numeric, 2)
              when nullif(j ->> 'discount_pct', '')::numeric > 0 then round(b.price * (1 - (j ->> 'discount_pct')::numeric / 100), 2)
         end,
         left(nullif(j ->> 'discount_until', ''), 10),
         j ? 'discount_pct'
  from products p
  cross join lateral (select to_jsonb(p) as j) x
  cross join lateral (select coalesce(nullif(p.retail_bottle, 0), p.list_box)::numeric as price) b
  where p.brand = 'boosthaus' and coalesce((j ->> 'active')::boolean, true)
  order by 1;
$$;

revoke all on function public.boosthaus_parts() from public;
grant execute on function public.boosthaus_parts() to anon, authenticated;

-- Check: you should see your BOOSTHAUS parts with their prices.
select name, engine, price, sale, until from public.boosthaus_parts() order by engine, name;
