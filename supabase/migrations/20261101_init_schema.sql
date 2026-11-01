-- ExpenseMate Initial Schema & RLS Migration

-- 1. Profiles
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name TEXT NOT NULL DEFAULT '',
    preferred_currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    timezone TEXT NOT NULL DEFAULT 'UTC',
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 2. Accounts
CREATE TABLE IF NOT EXISTS public.accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('cash', 'bank', 'upi', 'card', 'other')),
    opening_balance NUMERIC(14,2) NOT NULL DEFAULT 0.00,
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    archived_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 3. Categories (system defaults have user_id IS NULL)
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense')),
    icon_key TEXT NOT NULL,
    color_key TEXT NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 4. Transactions
CREATE TABLE IF NOT EXISTS public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    account_id UUID NOT NULL REFERENCES public.accounts(id) ON DELETE RESTRICT,
    category_id UUID NOT NULL REFERENCES public.categories(id) ON DELETE RESTRICT,
    type TEXT NOT NULL CHECK (type IN ('income', 'expense', 'transfer')),
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    description TEXT NOT NULL DEFAULT '',
    merchant TEXT,
    payment_method TEXT,
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    deleted_at TIMESTAMPTZ
);

-- 5. Budgets
CREATE TABLE IF NOT EXISTS public.budgets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    category_id UUID REFERENCES public.categories(id) ON DELETE CASCADE,
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    CONSTRAINT valid_budget_period CHECK (period_end >= period_start)
);

-- 6. Savings Goals
CREATE TABLE IF NOT EXISTS public.savings_goals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    target_amount NUMERIC(14,2) NOT NULL CHECK (target_amount > 0),
    current_amount NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (current_amount >= 0),
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    target_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'paused', 'completed', 'archived')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 7. Goal Contributions
CREATE TABLE IF NOT EXISTS public.goal_contributions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    goal_id UUID NOT NULL REFERENCES public.savings_goals(id) ON DELETE CASCADE,
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
    note TEXT
);

-- 8. Recurring Rules
CREATE TABLE IF NOT EXISTS public.recurring_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    account_id UUID NOT NULL REFERENCES public.accounts(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES public.categories(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
    amount NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    frequency TEXT NOT NULL CHECK (frequency IN ('daily', 'weekly', 'monthly', 'yearly')),
    start_date DATE NOT NULL,
    end_date DATE,
    next_run_at TIMESTAMPTZ NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 9. Reminder Preferences
CREATE TABLE IF NOT EXISTS public.reminder_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    budget_alerts BOOLEAN NOT NULL DEFAULT true,
    weekly_summary BOOLEAN NOT NULL DEFAULT false,
    reminder_time TIME NOT NULL DEFAULT '20:00:00',
    timezone TEXT NOT NULL DEFAULT 'UTC'
);

-- 10. User Settings
CREATE TABLE IF NOT EXISTS public.user_settings (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    theme_mode TEXT NOT NULL DEFAULT 'system' CHECK (theme_mode IN ('system', 'light', 'dark')),
    locale TEXT NOT NULL DEFAULT 'en_US',
    currency VARCHAR(3) NOT NULL DEFAULT 'USD',
    biometric_enabled BOOLEAN NOT NULL DEFAULT false,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_transactions_user_occurred ON public.transactions(user_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_user_type_occurred ON public.transactions(user_id, type, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_user_category_occurred ON public.transactions(user_id, category_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_budgets_user_period ON public.budgets(user_id, period_start, period_end);
CREATE INDEX IF NOT EXISTS idx_recurring_user_active_next ON public.recurring_rules(user_id, is_active, next_run_at);

-- Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budgets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.savings_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.goal_contributions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recurring_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reminder_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
CREATE POLICY "Users can view own profile" ON public.profiles FOR SELECT USING (id = auth.uid());
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (id = auth.uid());
CREATE POLICY "Users can insert own profile" ON public.profiles FOR INSERT WITH CHECK (id = auth.uid());

-- Accounts Policies
CREATE POLICY "Users can manage own accounts" ON public.accounts FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Categories Policies
CREATE POLICY "Users can view system and own categories" ON public.categories FOR SELECT USING (user_id IS NULL OR user_id = auth.uid());
CREATE POLICY "Users can insert own categories" ON public.categories FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can update own categories" ON public.categories FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can delete own categories" ON public.categories FOR DELETE USING (user_id = auth.uid());

-- Transactions Policies
CREATE POLICY "Users can manage own transactions" ON public.transactions FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Budgets Policies
CREATE POLICY "Users can manage own budgets" ON public.budgets FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Savings Goals Policies
CREATE POLICY "Users can manage own goals" ON public.savings_goals FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Goal Contributions Policies
CREATE POLICY "Users can manage own contributions" ON public.goal_contributions FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Recurring Rules Policies
CREATE POLICY "Users can manage own recurring rules" ON public.recurring_rules FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Reminder Preferences Policies
CREATE POLICY "Users can manage own reminder preferences" ON public.reminder_preferences FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- User Settings Policies
CREATE POLICY "Users can manage own user settings" ON public.user_settings FOR ALL USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Default System Categories
INSERT INTO public.categories (name, transaction_type, icon_key, color_key, is_default, user_id) VALUES
-- Expense Categories
('Food', 'expense', 'restaurant', '#FF8A65', true, NULL),
('Groceries', 'expense', 'shopping_cart', '#4DB6AC', true, NULL),
('Transport', 'expense', 'directions_car', '#64B5F6', true, NULL),
('Housing', 'expense', 'home', '#BA68C8', true, NULL),
('Utilities', 'expense', 'bolt', '#FFD54F', true, NULL),
('Shopping', 'expense', 'shopping_bag', '#F06292', true, NULL),
('Health', 'expense', 'medical_services', '#E57373', true, NULL),
('Education', 'expense', 'school', '#7986CB', true, NULL),
('Entertainment', 'expense', 'movie', '#A1887F', true, NULL),
('Travel', 'expense', 'flight', '#4DD0E1', true, NULL),
('Personal care', 'expense', 'spa', '#81C784', true, NULL),
('Other', 'expense', 'more_horiz', '#90A4AE', true, NULL),
-- Income Categories
('Salary', 'income', 'payments', '#4CAF50', true, NULL),
('Freelance', 'income', 'work', '#26A69A', true, NULL),
('Business', 'income', 'store', '#42A5F5', true, NULL),
('Gift', 'income', 'card_giftcard', '#AB47BC', true, NULL),
('Interest', 'income', 'savings', '#FFA726', true, NULL),
('Other', 'income', 'account_balance_wallet', '#78909C', true, NULL)
ON CONFLICT DO NOTHING;

