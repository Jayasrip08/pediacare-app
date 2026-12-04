-- Migration: 20260106000000_subscriptions.sql
-- Add SaaS subscription tier tracking (basic, plus, pro) with 30-day free Basic trial

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS subscription_tier text NOT NULL DEFAULT 'basic'
    CHECK (subscription_tier IN ('basic', 'plus', 'pro')),
  ADD COLUMN IF NOT EXISTS trial_started_at timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN IF NOT EXISTS subscription_expires_at timestamptz;
