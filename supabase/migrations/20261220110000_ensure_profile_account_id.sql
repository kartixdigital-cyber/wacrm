-- Ensure every profile belongs to an account.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS account_id UUID
    REFERENCES public.accounts(id) ON DELETE CASCADE;

ALTER TABLE public.profiles
  ALTER COLUMN account_id SET NOT NULL;
