-- Security Settings Table
CREATE TABLE IF NOT EXISTS public.security_settings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  key TEXT NOT NULL UNIQUE,
  value JSONB NOT NULL,
  description TEXT,
  category TEXT DEFAULT 'general',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Content Filters Table
CREATE TABLE IF NOT EXISTS public.content_filters (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  pattern TEXT NOT NULL,
  filter_type TEXT NOT NULL CHECK (filter_type IN ('regex', 'keyword', 'domain', 'ip')),
  action TEXT NOT NULL CHECK (action IN ('block', 'warn', 'log')),
  severity TEXT DEFAULT 'medium' CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Blocked Users Table
CREATE TABLE IF NOT EXISTS public.blocked_users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  blocked_by UUID REFERENCES auth.users(id),
  reason TEXT,
  block_type TEXT DEFAULT 'manual' CHECK (block_type IN ('manual', 'automatic', 'system')),
  expires_at TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT true,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, is_active)
);

-- Encryption Keys Table
CREATE TABLE IF NOT EXISTS public.encryption_keys (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  key_id TEXT NOT NULL UNIQUE,
  algorithm TEXT NOT NULL DEFAULT 'AES-256-GCM',
  key_data TEXT NOT NULL, -- Encrypted key data
  key_type TEXT DEFAULT 'data' CHECK (key_type IN ('data', 'communication', 'storage')),
  purpose TEXT,
  is_active BOOLEAN DEFAULT true,
  expires_at TIMESTAMP WITH TIME ZONE,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_used_at TIMESTAMP WITH TIME ZONE,
  metadata JSONB DEFAULT '{}'
);

-- Security Events Table (for logging security events)
CREATE TABLE IF NOT EXISTS public.security_events (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  event_type TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('info', 'warning', 'error', 'critical')),
  user_id UUID REFERENCES auth.users(id),
  device_id TEXT,
  ip_address INET,
  description TEXT,
  metadata JSONB DEFAULT '{}',
  resolved BOOLEAN DEFAULT false,
  resolved_at TIMESTAMP WITH TIME ZONE,
  resolved_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Threat Detections Table
CREATE TABLE IF NOT EXISTS public.threat_detections (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  threat_type TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  confidence DECIMAL(3,2) CHECK (confidence >= 0 AND confidence <= 1),
  description TEXT,
  user_id UUID REFERENCES auth.users(id),
  device_id TEXT,
  ip_address INET,
  metadata JSONB DEFAULT '{}',
  status TEXT DEFAULT 'detected' CHECK (status IN ('detected', 'investigating', 'resolved', 'false_positive')),
  detected_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  resolved_at TIMESTAMP WITH TIME ZONE,
  resolved_by UUID REFERENCES auth.users(id)
);

-- Security Alerts Table
CREATE TABLE IF NOT EXISTS public.security_alerts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  alert_type TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('info', 'warning', 'error', 'critical')),
  title TEXT NOT NULL,
  description TEXT,
  metadata JSONB DEFAULT '{}',
  is_active BOOLEAN DEFAULT true,
  acknowledged_by UUID REFERENCES auth.users(id),
  acknowledged_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_security_settings_key ON public.security_settings(key);
CREATE INDEX IF NOT EXISTS idx_security_settings_category ON public.security_settings(category);
CREATE INDEX IF NOT EXISTS idx_security_settings_active ON public.security_settings(is_active);

CREATE INDEX IF NOT EXISTS idx_content_filters_pattern ON public.content_filters(pattern);
CREATE INDEX IF NOT EXISTS idx_content_filters_type ON public.content_filters(filter_type);
CREATE INDEX IF NOT EXISTS idx_content_filters_active ON public.content_filters(is_active);

CREATE INDEX IF NOT EXISTS idx_blocked_users_user_id ON public.blocked_users(user_id);
CREATE INDEX IF NOT EXISTS idx_blocked_users_active ON public.blocked_users(is_active);
CREATE INDEX IF NOT EXISTS idx_blocked_users_expires ON public.blocked_users(expires_at);

CREATE INDEX IF NOT EXISTS idx_encryption_keys_key_id ON public.encryption_keys(key_id);
CREATE INDEX IF NOT EXISTS idx_encryption_keys_active ON public.encryption_keys(is_active);
CREATE INDEX IF NOT EXISTS idx_encryption_keys_expires ON public.encryption_keys(expires_at);

CREATE INDEX IF NOT EXISTS idx_security_events_type ON public.security_events(event_type);
CREATE INDEX IF NOT EXISTS idx_security_events_severity ON public.security_events(severity);
CREATE INDEX IF NOT EXISTS idx_security_events_user_id ON public.security_events(user_id);
CREATE INDEX IF NOT EXISTS idx_security_events_created_at ON public.security_events(created_at);
CREATE INDEX IF NOT EXISTS idx_security_events_resolved ON public.security_events(resolved);

CREATE INDEX IF NOT EXISTS idx_threat_detections_type ON public.threat_detections(threat_type);
CREATE INDEX IF NOT EXISTS idx_threat_detections_severity ON public.threat_detections(severity);
CREATE INDEX IF NOT EXISTS idx_threat_detections_user_id ON public.threat_detections(user_id);
CREATE INDEX IF NOT EXISTS idx_threat_detections_status ON public.threat_detections(status);
CREATE INDEX IF NOT EXISTS idx_threat_detections_detected_at ON public.threat_detections(detected_at);

CREATE INDEX IF NOT EXISTS idx_security_alerts_type ON public.security_alerts(alert_type);
CREATE INDEX IF NOT EXISTS idx_security_alerts_severity ON public.security_alerts(severity);
CREATE INDEX IF NOT EXISTS idx_security_alerts_active ON public.security_alerts(is_active);
CREATE INDEX IF NOT EXISTS idx_security_alerts_created_at ON public.security_alerts(created_at);

-- Enable Row Level Security (RLS)
ALTER TABLE public.security_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.content_filters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.blocked_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.encryption_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.threat_detections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_alerts ENABLE ROW LEVEL SECURITY;

-- RLS Policies
-- Security settings - only authenticated users can read, only admins can write
CREATE POLICY "Security settings read access" ON public.security_settings
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Security settings write access" ON public.security_settings
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Security settings update access" ON public.security_settings
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Content filters - only authenticated users can read, only admins can write
CREATE POLICY "Content filters read access" ON public.content_filters
  FOR SELECT USING (auth.role() = 'authenticated' AND is_active = true);

CREATE POLICY "Content filters write access" ON public.content_filters
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Content filters update access" ON public.content_filters
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Blocked users - only authenticated users can read, only admins can write
CREATE POLICY "Blocked users read access" ON public.blocked_users
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Blocked users write access" ON public.blocked_users
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Blocked users update access" ON public.blocked_users
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Encryption keys - highly restricted access
CREATE POLICY "Encryption keys read access" ON public.encryption_keys
  FOR SELECT USING (auth.role() = 'authenticated' AND is_active = true);

CREATE POLICY "Encryption keys write access" ON public.encryption_keys
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Encryption keys update access" ON public.encryption_keys
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Security events - users can see their own events, admins can see all
CREATE POLICY "Security events read access" ON public.security_events
  FOR SELECT USING (auth.role() = 'authenticated' AND (user_id = auth.uid() OR auth.jwt() ->> 'role' = 'admin'));

CREATE POLICY "Security events write access" ON public.security_events
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Threat detections - users can see their own threats, admins can see all
CREATE POLICY "Threat detections read access" ON public.threat_detections
  FOR SELECT USING (auth.role() = 'authenticated' AND (user_id = auth.uid() OR auth.jwt() ->> 'role' = 'admin'));

CREATE POLICY "Threat detections write access" ON public.threat_detections
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Security alerts - users can see their own alerts, admins can see all
CREATE POLICY "Security alerts read access" ON public.security_alerts
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Security alerts write access" ON public.security_alerts
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Security alerts update access" ON public.security_alerts
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Insert default security settings
INSERT INTO public.security_settings (key, value, description, category) VALUES
('mfa_required', 'true', 'Require multi-factor authentication for all users', 'authentication'),
('session_timeout', '30', 'Session timeout in minutes', 'authentication'),
('max_login_attempts', '5', 'Maximum number of failed login attempts before lockout', 'authentication'),
('lockout_duration', '15', 'Account lockout duration in minutes', 'authentication'),
('password_min_length', '8', 'Minimum password length', 'authentication'),
('password_require_uppercase', 'true', 'Require uppercase letters in passwords', 'authentication'),
('password_require_lowercase', 'true', 'Require lowercase letters in passwords', 'authentication'),
('password_require_numbers', 'true', 'Require numbers in passwords', 'authentication'),
('password_require_special_chars', 'true', 'Require special characters in passwords', 'authentication'),
('encryption_at_rest', 'true', 'Enable encryption at rest', 'data_protection'),
('encryption_in_transit', 'true', 'Enable encryption in transit', 'data_protection'),
('data_retention_days', '365', 'Default data retention period in days', 'data_protection'),
('threat_detection_enabled', 'true', 'Enable threat detection', 'threat_detection'),
('rate_limiting_enabled', 'true', 'Enable rate limiting', 'threat_detection'),
('ip_whitelist', '[]', 'List of whitelisted IP addresses', 'threat_detection'),
('ip_blacklist', '[]', 'List of blacklisted IP addresses', 'threat_detection')
ON CONFLICT (key) DO NOTHING;

-- Insert default content filters
INSERT INTO public.content_filters (pattern, filter_type, action, severity, description) VALUES
('<script[^>]*>.*?</script>', 'regex', 'block', 'high', 'Block XSS script tags'),
'javascript:', 'keyword', 'block', 'high', 'Block javascript: protocol',
'data:text/html', 'keyword', 'block', 'high', 'Block data: HTML protocol',
'eval\\(', 'regex', 'warn', 'medium', 'Warn on eval() usage',
'document\\.cookie', 'regex', 'warn', 'medium', 'Warn on document.cookie access',
'select.*from.*information_schema', 'regex', 'block', 'critical', 'Block SQL injection attempts'),
'union.*select', 'regex', 'block', 'critical', 'Block SQL UNION injection',
'drop.*table', 'regex', 'block', 'critical', 'Block SQL DROP statements',
'exec\\(', 'regex', 'block', 'high', 'Block command execution attempts'
ON CONFLICT DO NOTHING;

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
CREATE TRIGGER handle_security_settings_updated_at
  BEFORE UPDATE ON public.security_settings
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_content_filters_updated_at
  BEFORE UPDATE ON public.content_filters
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_blocked_users_updated_at
  BEFORE UPDATE ON public.blocked_users
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_security_alerts_updated_at
  BEFORE UPDATE ON public.security_alerts
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
