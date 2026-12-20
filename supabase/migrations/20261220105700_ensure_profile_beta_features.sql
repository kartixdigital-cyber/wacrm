-- Ensure dashboard profile feature flags exist on every environment.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS beta_features TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[];
