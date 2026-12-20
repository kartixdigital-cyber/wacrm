-- Ensure profiles expose the account role expected by the dashboard.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS account_role public.account_role_enum;

UPDATE public.profiles
SET account_role = 'owner'::public.account_role_enum
WHERE account_role IS NULL;

ALTER TABLE public.profiles
  ALTER COLUMN account_role SET NOT NULL;
