-- EduConnect Resource Library Database Schema
-- This schema supports pgvector for semantic search and advanced resource management

-- Enable pgvector extension for vector embeddings
CREATE EXTENSION IF NOT EXISTS vector;

-- Resource Categories for organizing content
CREATE TABLE IF NOT EXISTS resource_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    icon VARCHAR(100),
    color VARCHAR(20),
    parent_id UUID REFERENCES resource_categories(id) ON DELETE SET NULL,
    sort_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_category_name_per_school UNIQUE(school_id, name, parent_id)
);

-- Enhanced Resources table with pgvector support
CREATE TABLE IF NOT EXISTS resources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    uploaded_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    category_id UUID REFERENCES resource_categories(id) ON DELETE SET NULL,
    
    -- Basic resource information
    title VARCHAR(500) NOT NULL,
    description TEXT,
    content TEXT, -- Extracted text content for search
    file_path VARCHAR(1000),
    file_type VARCHAR(50) NOT NULL,
    file_size BIGINT,
    mime_type VARCHAR(255),
    thumbnail_url VARCHAR(1000),
    preview_url VARCHAR(1000),
    download_url VARCHAR(1000),
    
    -- Vector embeddings for semantic search
    embedding vector(1536), -- OpenAI embedding dimension
    search_vector tsvector, -- Full-text search vector
    
    -- Metadata and classification
    metadata JSONB DEFAULT '{}',
    quality_score DECIMAL(3,2) CHECK (quality_score >= 0 AND quality_score <= 5),
    popularity_score DECIMAL(10,2) DEFAULT 0,
    usage_count INTEGER DEFAULT 0,
    
    -- Access control
    is_public BOOLEAN DEFAULT false,
    access_level VARCHAR(20) DEFAULT 'private' CHECK (access_level IN ('private', 'school', 'class', 'public')),
    
    -- Versioning and relationships
    version INTEGER DEFAULT 1,
    parent_resource_id UUID REFERENCES resources(id) ON DELETE CASCADE,
    
    -- Status and timestamps
    status VARCHAR(20) DEFAULT 'uploading' CHECK (status IN ('uploading', 'processing', 'ready', 'failed', 'archived', 'deleted')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    accessed_at TIMESTAMP WITH TIME ZONE
);

-- Resource Tags for semantic tagging
CREATE TABLE IF NOT EXISTS resource_tags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) DEFAULT 'custom' CHECK (type IN ('subject', 'topic', 'skill', 'difficulty', 'grade_level', 'language', 'format', 'custom', 'auto_generated')),
    category VARCHAR(100),
    confidence DECIMAL(3,2) CHECK (confidence >= 0 AND confidence <= 1),
    is_auto_generated BOOLEAN DEFAULT false,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_resource_tag UNIQUE(resource_id, name, type)
);

-- Resource Collections and Playlists
CREATE TABLE IF NOT EXISTS resource_collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    is_public BOOLEAN DEFAULT false,
    is_playlist BOOLEAN DEFAULT false,
    thumbnail_url VARCHAR(1000),
    order_array INTEGER[] DEFAULT '{}',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Collection-Resource Relationships
CREATE TABLE IF NOT EXISTS collection_resources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    collection_id UUID NOT NULL REFERENCES resource_collections(id) ON DELETE CASCADE,
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    order_index INTEGER DEFAULT 0,
    added_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    added_by UUID REFERENCES users(id) ON DELETE SET NULL,
    
    CONSTRAINT unique_collection_resource UNIQUE(collection_id, resource_id)
);

-- Resource Permissions for fine-grained access control
CREATE TABLE IF NOT EXISTS resource_permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id VARCHAR(50),
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    permission VARCHAR(20) NOT NULL CHECK (permission IN ('view', 'download', 'edit', 'delete', 'share', 'comment', 'rate')),
    granted_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    granted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT unique_resource_permission UNIQUE(resource_id, user_id, permission),
    CONSTRAINT permission_target_check CHECK (
        (user_id IS NOT NULL) OR 
        (role_id IS NOT NULL) OR 
        (class_id IS NOT NULL)
    )
);

-- Resource Ratings and Feedback
CREATE TABLE IF NOT EXISTS resource_ratings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    feedback TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_resource_rating UNIQUE(resource_id, user_id)
);

-- Resource Comments and Discussions
CREATE TABLE IF NOT EXISTS resource_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    parent_id UUID REFERENCES resource_comments(id) ON DELETE CASCADE,
    is_resolved BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Comment Reactions
CREATE TABLE IF NOT EXISTS comment_reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    comment_id UUID NOT NULL REFERENCES resource_comments(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    reaction_type VARCHAR(20) NOT NULL CHECK (reaction_type IN ('like', 'love', 'laugh', 'wow', 'sad', 'angry')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_comment_reaction UNIQUE(comment_id, user_id, reaction_type)
);

-- Resource Analytics and Usage Tracking
CREATE TABLE IF NOT EXISTS resource_analytics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    views INTEGER DEFAULT 0,
    downloads INTEGER DEFAULT 0,
    shares INTEGER DEFAULT 0,
    unique_viewers INTEGER DEFAULT 0,
    average_view_time INTEGER DEFAULT 0, -- in seconds
    completion_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_resource_analytics UNIQUE(resource_id, date)
);

-- Detailed Resource Usage Events
CREATE TABLE IF NOT EXISTS resource_usage_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    event_type VARCHAR(50) NOT NULL CHECK (event_type IN ('viewed', 'downloaded', 'shared', 'rated', 'commented', 'bookmarked')),
    session_id VARCHAR(255),
    ip_address INET,
    user_agent TEXT,
    referrer VARCHAR(1000),
    duration_seconds INTEGER,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Resource Sections for detailed analytics (chapters, pages, time segments)
CREATE TABLE IF NOT EXISTS resource_sections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    title VARCHAR(500) NOT NULL,
    start_time INTEGER, -- for video/audio in seconds
    end_time INTEGER,   -- for video/audio in seconds
    page_number INTEGER, -- for documents
    view_count INTEGER DEFAULT 0,
    average_time_spent INTEGER DEFAULT 0, -- in seconds
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- User Resource Interactions
CREATE TABLE IF NOT EXISTS user_resource_interactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    resource_id UUID NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    interaction_type VARCHAR(50) NOT NULL CHECK (interaction_type IN ('viewed', 'bookmarked', 'rated', 'commented', 'downloaded', 'shared')),
    interaction_data JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_user_resource_interaction UNIQUE(user_id, resource_id, interaction_type)
);

-- Search History and Saved Searches
CREATE TABLE IF NOT EXISTS user_search_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    search_query TEXT NOT NULL,
    filters JSONB DEFAULT '{}',
    results_count INTEGER,
    clicked_resource_id UUID REFERENCES resources(id) ON DELETE SET NULL,
    search_time_ms INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Saved Searches
CREATE TABLE IF NOT EXISTS saved_searches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    search_query TEXT NOT NULL,
    filters JSONB DEFAULT '{}',
    is_alert BOOLEAN DEFAULT false,
    alert_frequency VARCHAR(20) DEFAULT 'weekly' CHECK (alert_frequency IN ('daily', 'weekly', 'monthly')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Recommendation Cache
CREATE TABLE IF NOT EXISTS recommendation_cache (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    context JSONB DEFAULT '{}',
    algorithm VARCHAR(50) NOT NULL,
    resource_ids UUID[] NOT NULL,
    confidence_scores DECIMAL[],
    reasons JSONB[],
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for Performance

-- Vector similarity search index
CREATE INDEX idx_resources_embedding ON resources USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- Full-text search index
CREATE INDEX idx_resources_search_vector ON resources USING gin(search_vector);

-- Resource metadata indexes
CREATE INDEX idx_resources_school_id ON resources(school_id);
CREATE INDEX idx_resources_uploaded_by ON resources(uploaded_by);
CREATE INDEX idx_resources_category_id ON resources(category_id);
CREATE INDEX idx_resources_file_type ON resources(file_type);
CREATE INDEX idx_resources_status ON resources(status);
CREATE INDEX idx_resources_is_public ON resources(is_public);
CREATE INDEX idx_resources_access_level ON resources(access_level);
CREATE INDEX idx_resources_quality_score ON resources(quality_score DESC);
CREATE INDEX idx_resources_popularity_score ON resources(popularity_score DESC);
CREATE INDEX idx_resources_created_at ON resources(created_at DESC);
CREATE INDEX idx_resources_updated_at ON resources(updated_at DESC);

-- Composite indexes for common queries
CREATE INDEX idx_resources_school_status ON resources(school_id, status);
CREATE INDEX idx_resources_school_public ON resources(school_id, is_public);
CREATE INDEX idx_resources_category_type ON resources(category_id, file_type);
CREATE INDEX idx_resources_quality_public ON resources(quality_score DESC, is_public) WHERE is_public = true;

-- Tag indexes
CREATE INDEX idx_resource_tags_resource_id ON resource_tags(resource_id);
CREATE INDEX idx_resource_tags_name ON resource_tags(name);
CREATE INDEX idx_resource_tags_type ON resource_tags(type);
CREATE INDEX idx_resource_tags_auto_generated ON resource_tags(is_auto_generated);

-- Collection indexes
CREATE INDEX idx_resource_collections_school_id ON resource_collections(school_id);
CREATE INDEX idx_resource_collections_created_by ON resource_collections(created_by);
CREATE INDEX idx_resource_collections_is_public ON resource_collections(is_public);

-- Analytics indexes
CREATE INDEX idx_resource_analytics_resource_id ON resource_analytics(resource_id);
CREATE INDEX idx_resource_analytics_date ON resource_analytics(date);
CREATE INDEX idx_resource_usage_events_resource_id ON resource_usage_events(resource_id);
CREATE INDEX idx_resource_usage_events_user_id ON resource_usage_events(user_id);
CREATE INDEX idx_resource_usage_events_created_at ON resource_usage_events(created_at DESC);

-- Search indexes
CREATE INDEX idx_user_search_history_user_id ON user_search_history(user_id);
CREATE INDEX idx_user_search_history_created_at ON user_search_history(created_at DESC);
CREATE INDEX idx_saved_searches_user_id ON saved_searches(user_id);

-- Triggers for Automatic Updates

-- Update search vector when resource content changes
CREATE OR REPLACE FUNCTION update_resource_search_vector()
RETURNS TRIGGER AS $$
BEGIN
    NEW.search_vector := 
        setweight(to_tsvector('english', COALESCE(NEW.title, '')), 'A') ||
        setweight(to_tsvector('english', COALESCE(NEW.description, '')), 'B') ||
        setweight(to_tsvector('english', COALESCE(NEW.content, '')), 'C') ||
        setweight(to_tsvector('english', COALESCE(NEW.metadata->>'subject', '')), 'D') ||
        setweight(to_tsvector('english', COALESCE(NEW.metadata->>'gradeLevel', '')), 'D');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_resource_search_vector
    BEFORE INSERT OR UPDATE ON resources
    FOR EACH ROW EXECUTE FUNCTION update_resource_search_vector();

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_resources_updated_at
    BEFORE UPDATE ON resources
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_resource_categories_updated_at
    BEFORE UPDATE ON resource_categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_resource_collections_updated_at
    BEFORE UPDATE ON resource_collections
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Update popularity score based on usage
CREATE OR REPLACE FUNCTION update_popularity_score()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE resources 
    SET popularity_score = (
        SELECT 
            (views * 1.0 + 
             downloads * 2.0 + 
             shares * 3.0 + 
             COALESCE(average_view_time, 0) * 0.01) * 
            (1 + (quality_score - 3) * 0.1)
        FROM resource_analytics 
        WHERE resource_id = NEW.resource_id 
        AND date >= CURRENT_DATE - INTERVAL '30 days'
        ORDER BY date DESC 
        LIMIT 1
    )
    WHERE id = NEW.resource_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_popularity_score
    AFTER INSERT OR UPDATE ON resource_analytics
    FOR EACH ROW EXECUTE FUNCTION update_popularity_score();

-- Row Level Security Policies

-- Enable RLS on all tables
ALTER TABLE resources ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_collections ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE resource_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_search_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE saved_searches ENABLE ROW LEVEL SECURITY;

-- Resource access policies
CREATE POLICY "Users can view school resources" ON resources
    FOR SELECT USING (
        school_id IN (
            SELECT id FROM schools 
            WHERE tenant_id = current_setting('app.current_tenant')::uuid
        ) AND (
            is_public = true OR
            uploaded_by = auth.uid() OR
            id IN (
                SELECT resource_id FROM resource_permissions 
                WHERE user_id = auth.uid() AND permission = 'view'
            )
        )
    );

CREATE POLICY "Users can insert resources" ON resources
    FOR INSERT WITH CHECK (
        school_id IN (
            SELECT id FROM schools 
            WHERE tenant_id = current_setting('app.current_tenant')::uuid
        ) AND uploaded_by = auth.uid()
    );

CREATE POLICY "Users can update their own resources" ON resources
    FOR UPDATE USING (
        uploaded_by = auth.uid() OR
        id IN (
            SELECT resource_id FROM resource_permissions 
            WHERE user_id = auth.uid() AND permission = 'edit'
        )
    );

CREATE POLICY "Users can delete their own resources" ON resources
    FOR DELETE USING (
        uploaded_by = auth.uid() OR
        id IN (
            SELECT resource_id FROM resource_permissions 
            WHERE user_id = auth.uid() AND permission = 'delete'
        )
    );

-- Similar policies for other tables...

-- Functions for Semantic Search

CREATE OR REPLACE FUNCTION semantic_search_resources(
    search_vector vector,
    search_query text DEFAULT '',
    filter_types text[] DEFAULT '{}',
    filter_categories uuid[] DEFAULT '{}',
    filter_subjects text[] DEFAULT '{}',
    filter_grade_levels text[] DEFAULT '{}',
    limit_count integer DEFAULT 20,
    offset_count integer DEFAULT 0
)
RETURNS TABLE(
    resources jsonb,
    total bigint,
    facets jsonb,
    suggestions text[],
    related_queries text[],
    search_time float
) AS $$
DECLARE
    start_time timestamp := clock_timestamp();
    result_count bigint;
BEGIN
    -- Main semantic search query
    RETURN QUERY
    SELECT 
        jsonb_agg(
            jsonb_build_object(
                'id', r.id,
                'title', r.title,
                'description', r.description,
                'file_type', r.file_type,
                'file_size', r.file_size,
                'thumbnail_url', r.thumbnail_url,
                'quality_score', r.quality_score,
                'popularity_score', r.popularity_score,
                'similarity', 1 - (r.embedding <=> search_vector),
                'created_at', r.created_at,
                'updated_at', r.updated_at
            ) ORDER BY (r.embedding <=> search_vector)
        ) as resources,
        (SELECT COUNT(*) FROM resources r WHERE 
            r.school_id IN (SELECT id FROM schools WHERE tenant_id = current_setting('app.current_tenant')::uuid)
            AND r.status = 'ready'
            AND (filter_types = '{}' OR r.file_type = ANY(filter_types))
            AND (filter_categories = '{}' OR r.category_id = ANY(filter_categories))
            AND (filter_subjects = '{}' OR r.metadata->>'subject' = ANY(filter_subjects))
            AND (filter_grade_levels = '{}' OR r.metadata->>'gradeLevel' = ANY(filter_grade_levels))
        ) as total,
        jsonb_build_object() as facets,
        ARRAY[]::text[] as suggestions,
        ARRAY[]::text[] as related_queries,
        EXTRACT(EPOCH FROM (clock_timestamp() - start_time)) as search_time
    FROM resources r
    WHERE 
        r.school_id IN (SELECT id FROM schools WHERE tenant_id = current_setting('app.current_tenant')::uuid)
        AND r.status = 'ready'
        AND r.embedding IS NOT NULL
        AND (filter_types = '{}' OR r.file_type = ANY(filter_types))
        AND (filter_categories = '{}' OR r.category_id = ANY(filter_categories))
        AND (filter_subjects = '{}' OR r.metadata->>'subject' = ANY(filter_subjects))
        AND (filter_grade_levels = '{}' OR r.metadata->>'gradeLevel' = ANY(filter_grade_levels))
        AND (search_query = '' OR r.search_vector @@ plainto_tsquery('english', search_query))
    ORDER BY (r.embedding <=> search_vector)
    LIMIT limit_count
    OFFSET offset_count;
    
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Function for getting resource recommendations
CREATE OR REPLACE FUNCTION get_resource_recommendations(
    user_id uuid,
    context_class_id uuid DEFAULT NULL,
    context_assignment_id uuid DEFAULT NULL,
    context_resource_id uuid DEFAULT NULL,
    learning_objectives text[] DEFAULT '{}',
    limit_count integer DEFAULT 10,
    exclude_viewed boolean DEFAULT false,
    include_similar boolean DEFAULT true
)
RETURNS TABLE(
    recommendations jsonb
) AS $$
BEGIN
    RETURN QUERY
    WITH user_profile AS (
        SELECT 
            u.grade_level,
            u.subjects,
            u.learning_preferences
        FROM user_profiles up
        JOIN users u ON up.user_id = u.id
        WHERE up.user_id = user_id
    ),
    similar_resources AS (
        SELECT 
            r.id,
            1 - (r.embedding <=> (SELECT embedding FROM resources WHERE id = context_resource_id)) as similarity
        FROM resources r
        WHERE r.id != context_resource_id
        AND r.embedding IS NOT NULL
        AND r.status = 'ready'
        ORDER BY similarity
        LIMIT 50
    ),
    collaborative_resources AS (
        SELECT 
            r.id,
            COUNT(*) as common_users
        FROM resources r
        JOIN resource_ratings rr1 ON r.id = rr1.resource_id
        JOIN resource_ratings rr2 ON rr1.user_id = rr2.user_id
        WHERE rr2.resource_id = context_resource_id
        AND rr1.resource_id != context_resource_id
        AND rr1.rating >= 4
        AND rr2.rating >= 4
        GROUP BY r.id
        ORDER BY common_users DESC
        LIMIT 50
    )
    SELECT jsonb_agg(
        jsonb_build_object(
            'resource', r.*,
            'reason', jsonb_build_object(
                'type', CASE 
                    WHEN sr.similarity > 0.8 THEN 'semantic_similarity'
                    WHEN cr.common_users > 0 THEN 'collaborative_filtering'
                    ELSE 'popularity_based'
                END,
                'confidence', GREATEST(
                    COALESCE(sr.similarity, 0) * 0.6,
                    COALESCE(cr.common_users, 0) * 0.01,
                    r.popularity_score * 0.001
                ),
                'explanation', CASE 
                    WHEN sr.similarity > 0.8 THEN 'Similar content based on AI analysis'
                    WHEN cr.common_users > 0 THEN 'Users who liked this also liked these'
                    ELSE 'Popular in your school'
                END
            ),
            'algorithm', 'hybrid'
        )
    ) as recommendations
    FROM resources r
    LEFT JOIN similar_resources sr ON r.id = sr.id
    LEFT JOIN collaborative_resources cr ON r.id = cr.id
    WHERE r.status = 'ready'
    AND (exclude_viewed = false OR r.id NOT IN (
        SELECT resource_id FROM user_resource_interactions 
        WHERE user_id = user_id AND interaction_type = 'viewed'
    ))
    ORDER BY 
        GREATEST(
            COALESCE(sr.similarity, 0) * 0.6,
            COALESCE(cr.common_users, 0) * 0.01,
            r.popularity_score * 0.001
        ) DESC
    LIMIT limit_count;
    
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Function to update resource quality score
CREATE OR REPLACE FUNCTION update_resource_quality_score(resource_id uuid)
RETURNS void AS $$
DECLARE
    avg_rating decimal;
    rating_count integer;
BEGIN
    SELECT 
        AVG(rating), 
        COUNT(*) 
    INTO avg_rating, rating_count
    FROM resource_ratings 
    WHERE resource_id = update_resource_quality_score.resource_id;
    
    UPDATE resources 
    SET quality_score = COALESCE(avg_rating, 0)
    WHERE id = resource_id;
END;
$$ LANGUAGE plpgsql;