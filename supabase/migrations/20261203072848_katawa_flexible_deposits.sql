-- Flexible initial payments; historic references retain their existing semantics.
alter table public.orders
  add column if not exists payment_amount_kes integer,
  add column if not exists amount_paid_kes integer,
  add column if not exists balance_due_kes integer generated always as (case when payment_amount_kes is not null then total - coalesce(amount_paid_kes,0) end) stored;
alter table public.custom_orders
  add column if not exists order_total_kes integer,
  add column if not exists payment_amount_kes integer,
  add column if not exists amount_paid_kes integer,
  add column if not exists balance_due_kes integer generated always as (case when payment_amount_kes is not null then order_total_kes - coalesce(amount_paid_kes,0) end) stored;
alter table public.orders add constraint orders_flexible_payment_check check (payment_amount_kes is null or (total is not null and payment_amount_kes between 3 and total and amount_paid_kes is not null and amount_paid_kes between 0 and payment_amount_kes));
alter table public.custom_orders add constraint custom_orders_flexible_payment_check check (payment_amount_kes is null or (order_total_kes is not null and payment_amount_kes between 3 and order_total_kes and amount_paid_kes is not null and amount_paid_kes between 0 and payment_amount_kes));
