-- Feature Flags Schema for EduConnect
-- This schema supports comprehensive feature flag management with targeting rules and analytics

-- Feature flags table
CREATE TABLE IF NOT EXISTS feature_flags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  type VARCHAR(50) NOT NULL CHECK (type IN ('boolean', 'string', 'number', 'json')),
  status VARCHAR(50) NOT NULL DEFAULT 'inactive' CHECK (status IN ('active', 'inactive', 'scheduled', 'expired')),
  value JSONB,
  default_value JSONB,
  targeting_type VARCHAR(50) NOT NULL DEFAULT 'all_users' CHECK (targeting_type IN ('all_users', 'percentage', 'user_list', 'user_attribute', 'tenant_list', 'tenant_attribute', 'region', 'device_type', 'custom_rule')),
  rollout_percentage INTEGER CHECK (rollout_percentage >= 0 AND rollout_percentage <= 100),
  start_date TIMESTAMP WITH TIME ZONE,
  end_date TIMESTAMP WITH TIME ZONE,
  tags TEXT[] DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_by UUID REFERENCES auth.users(id),
  metadata JSONB DEFAULT '{}',
  dependencies TEXT[] DEFAULT '{}'
);

-- Targeting rules table
CREATE TABLE IF NOT EXISTS feature_flag_targeting_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  feature_flag_id UUID NOT NULL REFERENCES feature_flags(id) ON DELETE CASCADE,
  type VARCHAR(50) NOT NULL CHECK (type IN ('all_users', 'percentage', 'user_list', 'user_attribute', 'tenant_list', 'tenant_attribute', 'region', 'device_type', 'custom_rule')),
  enabled BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rule conditions table
CREATE TABLE IF NOT EXISTS feature_flag_rule_conditions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  targeting_rule_id UUID NOT NULL REFERENCES feature_flag_targeting_rules(id) ON DELETE CASCADE,
  attribute VARCHAR(255) NOT NULL,
  operator VARCHAR(50) NOT NULL CHECK (operator IN ('equals', 'not_equals', 'contains', 'not_contains', 'starts_with', 'ends_with', 'greater_than', 'less_than', 'greater_than_or_equal', 'less_than_or_equal', 'in', 'not_in')),
  value JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Feature flag evaluations table (for analytics)
CREATE TABLE IF NOT EXISTS feature_flag_evaluations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  feature_flag_id UUID NOT NULL REFERENCES feature_flags(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  tenant_id UUID,
  evaluation_context JSONB,
  result_value JSONB,
  result_enabled BOOLEAN NOT NULL,
  result_reason VARCHAR(255),
  variation_id VARCHAR(255),
  timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  metadata JSONB DEFAULT '{}'
);

-- Feature flag analytics table (aggregated data)
CREATE TABLE IF NOT EXISTS feature_flag_analytics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  feature_flag_id UUID NOT NULL REFERENCES feature_flags(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  total_evaluations INTEGER DEFAULT 0,
  enabled_evaluations INTEGER DEFAULT 0,
  disabled_evaluations INTEGER DEFAULT 0,
  unique_users INTEGER DEFAULT 0,
  rollout_percentage INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(feature_flag_id, date)
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_feature_flags_key ON feature_flags(key);
CREATE INDEX IF NOT EXISTS idx_feature_flags_status ON feature_flags(status);
CREATE INDEX IF NOT EXISTS idx_feature_flags_tags ON feature_flags USING GIN(tags);
CREATE INDEX IF NOT EXISTS idx_feature_flags_created_at ON feature_flags(created_at);
CREATE INDEX IF NOT EXISTS idx_feature_flags_targeting_type ON feature_flags(targeting_type);

CREATE INDEX IF NOT EXISTS idx_targeting_rules_feature_flag_id ON feature_flag_targeting_rules(feature_flag_id);
CREATE INDEX IF NOT EXISTS idx_targeting_rules_type ON feature_flag_targeting_rules(type);
CREATE INDEX IF NOT EXISTS idx_targeting_rules_enabled ON feature_flag_targeting_rules(enabled);

CREATE INDEX IF NOT EXISTS idx_rule_conditions_targeting_rule_id ON feature_flag_rule_conditions(targeting_rule_id);
CREATE INDEX IF NOT EXISTS idx_rule_conditions_attribute ON feature_flag_rule_conditions(attribute);

CREATE INDEX IF NOT EXISTS idx_evaluations_feature_flag_id ON feature_flag_evaluations(feature_flag_id);
CREATE INDEX IF NOT EXISTS idx_evaluations_user_id ON feature_flag_evaluations(user_id);
CREATE INDEX IF NOT EXISTS idx_evaluations_tenant_id ON feature_flag_evaluations(tenant_id);
CREATE INDEX IF NOT EXISTS idx_evaluations_timestamp ON feature_flag_evaluations(timestamp);
CREATE INDEX IF NOT EXISTS idx_evaluations_result_enabled ON feature_flag_evaluations(result_enabled);

CREATE INDEX IF NOT EXISTS idx_analytics_feature_flag_id ON feature_flag_analytics(feature_flag_id);
CREATE INDEX IF NOT EXISTS idx_analytics_date ON feature_flag_analytics(date);

-- Row Level Security (RLS) for multi-tenant isolation
ALTER TABLE feature_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE feature_flag_targeting_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE feature_flag_rule_conditions ENABLE ROW LEVEL SECURITY;
ALTER TABLE feature_flag_evaluations ENABLE ROW LEVEL SECURITY;
ALTER TABLE feature_flag_analytics ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Feature flags can be read by all authenticated users, but only modified by admins
CREATE POLICY "Users can view feature flags" ON feature_flags
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage feature flags" ON feature_flags
  FOR ALL USING (
    auth.role() = 'authenticated' AND 
    auth.jwt() ->> 'role' = 'admin'
  );

-- Targeting rules follow the same pattern as feature flags
CREATE POLICY "Users can view targeting rules" ON feature_flag_targeting_rules
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage targeting rules" ON feature_flag_targeting_rules
  FOR ALL USING (
    auth.role() = 'authenticated' AND 
    auth.jwt() ->> 'role' = 'admin'
  );

-- Rule conditions follow the same pattern
CREATE POLICY "Users can view rule conditions" ON feature_flag_rule_conditions
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Admins can manage rule conditions" ON feature_flag_rule_conditions
  FOR ALL USING (
    auth.role() = 'authenticated' AND 
    auth.jwt() ->> 'role' = 'admin'
  );

-- Evaluations can be inserted by anyone, but only viewed by admins
CREATE POLICY "Users can insert evaluations" ON feature_flag_evaluations
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Admins can view evaluations" ON feature_flag_evaluations
  FOR SELECT USING (
    auth.role() = 'authenticated' AND 
    auth.jwt() ->> 'role' = 'admin'
  );

-- Analytics follow the same pattern as evaluations
CREATE POLICY "Users can insert analytics" ON feature_flag_analytics
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Admins can view analytics" ON feature_flag_analytics
  FOR SELECT USING (
    auth.role() = 'authenticated' AND 
    auth.jwt() ->> 'role' = 'admin'
  );

-- Functions for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for automatic timestamp updates
CREATE TRIGGER update_feature_flags_updated_at 
  BEFORE UPDATE ON feature_flags 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_targeting_rules_updated_at 
  BEFORE UPDATE ON feature_flag_targeting_rules 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_analytics_updated_at 
  BEFORE UPDATE ON feature_flag_analytics 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to aggregate evaluation data
CREATE OR REPLACE FUNCTION aggregate_feature_flag_analytics()
RETURNS void AS $$
BEGIN
  INSERT INTO feature_flag_analytics (
    feature_flag_id,
    date,
    total_evaluations,
    enabled_evaluations,
    disabled_evaluations,
    unique_users,
    rollout_percentage
  )
  SELECT 
    feature_flag_id,
    CURRENT_DATE - INTERVAL '1 day' as date,
    COUNT(*) as total_evaluations,
    COUNT(*) FILTER (WHERE result_enabled = true) as enabled_evaluations,
    COUNT(*) FILTER (WHERE result_enabled = false) as disabled_evaluations,
    COUNT(DISTINCT user_id) as unique_users,
    CASE 
      WHEN COUNT(*) FILTER (WHERE result_enabled = true) > 0 
      THEN ROUND((COUNT(*) FILTER (WHERE result_enabled = true) * 100.0 / COUNT(*)), 2)
      ELSE 0 
    END as rollout_percentage
  FROM feature_flag_evaluations
  WHERE timestamp >= CURRENT_DATE - INTERVAL '1 day' 
    AND timestamp < CURRENT_DATE
  GROUP BY feature_flag_id
  ON CONFLICT (feature_flag_id, date) 
  DO UPDATE SET
    total_evaluations = EXCLUDED.total_evaluations,
    enabled_evaluations = EXCLUDED.enabled_evaluations,
    disabled_evaluations = EXCLUDED.disabled_evaluations,
    unique_users = EXCLUDED.unique_users,
    rollout_percentage = EXCLUDED.rollout_percentage,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql;

-- Sample data for demonstration
INSERT INTO feature_flags (
  key, name, description, type, status, value, default_value, targeting_type, tags, created_by
) VALUES
  (
    'new-dashboard-ui',
    'New Dashboard UI',
    'Enable the new dashboard interface for selected users',
    'boolean',
    'active',
    'true',
    'false',
    'user_list',
    ARRAY['ui', 'dashboard', 'beta'],
    (SELECT id FROM auth.users WHERE email = 'admin@educonnect.com' LIMIT 1)
  ),
  (
    'advanced-analytics',
    'Advanced Analytics',
    'Enable advanced analytics features for premium tenants',
    'boolean',
    'active',
    'true',
    'false',
    'tenant_attribute',
    ARRAY['analytics', 'premium', 'tenant'],
    (SELECT id FROM auth.users WHERE email = 'admin@educonnect.com' LIMIT 1)
  ),
  (
    'mobile-app-features',
    'Mobile App Features',
    'Enable mobile-specific features',
    'json',
    'active',
    '{"enhanced_navigation": true, "offline_mode": true, "push_notifications": true}',
    '{"enhanced_navigation": false, "offline_mode": false, "push_notifications": false}',
    'device_type',
    ARRAY['mobile', 'app', 'features'],
    (SELECT id FROM auth.users WHERE email = 'admin@educonnect.com' LIMIT 1)
  ),
  (
    'ai-content-suggestions',
    'AI Content Suggestions',
    'Enable AI-powered content suggestions',
    'boolean',
    'scheduled',
    'true',
    'false',
    'percentage',
    ARRAY['ai', 'content', 'suggestions'],
    (SELECT id FROM auth.users WHERE email = 'admin@educonnect.com' LIMIT 1)
  );

-- Sample targeting rules
INSERT INTO feature_flag_targeting_rules (
  feature_flag_id, type, enabled
) VALUES
  (
    (SELECT id FROM feature_flags WHERE key = 'new-dashboard-ui'),
    'user_list',
    true
  ),
  (
    (SELECT id FROM feature_flags WHERE key = 'advanced-analytics'),
    'tenant_attribute',
    true
  ),
  (
    (SELECT id FROM feature_flags WHERE key = 'mobile-app-features'),
    'device_type',
    true
  );

-- Sample rule conditions
INSERT INTO feature_flag_rule_conditions (
  targeting_rule_id, attribute, operator, value
) VALUES
  (
    (SELECT tr.id FROM feature_flag_targeting_rules tr JOIN feature_flags f ON tr.feature_flag_id = f.id WHERE f.key = 'new-dashboard-ui'),
    'userId',
    'in',
    '["user1@example.com", "user2@example.com", "user3@example.com"]'
  ),
  (
    (SELECT tr.id FROM feature_flag_targeting_rules tr JOIN feature_flags f ON tr.feature_flag_id = f.id WHERE f.key = 'advanced-analytics'),
    'tenant.subscription',
    'equals',
    '"premium"'
  ),
  (
    (SELECT tr.id FROM feature_flag_targeting_rules tr JOIN feature_flags f ON tr.feature_flag_id = f.id WHERE f.key = 'mobile-app-features'),
    'deviceType',
    'in',
    '["mobile", "tablet"]'
  );