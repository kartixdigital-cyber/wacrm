-- Ensure the account ownership prerequisite exists before linking profiles.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'account_role_enum') THEN
    CREATE TYPE public.account_role_enum AS ENUM ('owner', 'admin', 'agent', 'viewer');
  END IF;
END
$$;

CREATE TABLE IF NOT EXISTS public.accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  owner_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_one_per_owner
  ON public.accounts(owner_user_id);

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS account_id UUID
    REFERENCES public.accounts(id) ON DELETE CASCADE;

DO $$
DECLARE
  profile_user RECORD;
  new_account_id UUID;
BEGIN
  FOR profile_user IN
    SELECT DISTINCT p.user_id, COALESCE(NULLIF(p.full_name, ''), NULLIF(p.email, ''), 'My account') AS account_name
    FROM public.profiles p
    WHERE p.account_id IS NULL
  LOOP
    INSERT INTO public.accounts (name, owner_user_id)
    VALUES (profile_user.account_name, profile_user.user_id)
    ON CONFLICT (owner_user_id) DO UPDATE SET updated_at = public.accounts.updated_at
    RETURNING id INTO new_account_id;

    UPDATE public.profiles
    SET account_id = new_account_id
    WHERE user_id = profile_user.user_id
      AND account_id IS NULL;
  END LOOP;
END
$$;

ALTER TABLE public.profiles
  ALTER COLUMN account_id SET NOT NULL;
