CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS knowledge_documents (
    id UUID PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    knowledge_base_id VARCHAR(64) NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    content_type VARCHAR(128),
    file_size_bytes BIGINT NOT NULL,
    vectorization_status VARCHAR(32) NOT NULL,
    chunk_count INTEGER NOT NULL DEFAULT 0,
    storage_path TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_knowledge_documents_tenant
ON knowledge_documents (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_knowledge_documents_kb
ON knowledge_documents (tenant_id, knowledge_base_id);

CREATE TABLE IF NOT EXISTS knowledge_chunks (
    id UUID PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    knowledge_base_id VARCHAR(64) NOT NULL,
    document_id UUID NOT NULL REFERENCES knowledge_documents(id) ON DELETE CASCADE,
    chunk_index INTEGER NOT NULL,
    content TEXT NOT NULL,
    embedding vector(1536) NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_knowledge_chunks_tenant_kb
ON knowledge_chunks (tenant_id, knowledge_base_id);

CREATE INDEX IF NOT EXISTS idx_knowledge_chunks_document
ON knowledge_chunks (document_id, chunk_index);

CREATE INDEX IF NOT EXISTS idx_knowledge_chunks_embedding_hnsw
ON knowledge_chunks
USING hnsw (embedding vector_cosine_ops);

CREATE TABLE IF NOT EXISTS ai_audit_logs (
    id UUID PRIMARY KEY,
    tenant_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    prompt TEXT NOT NULL,
    blocked BOOLEAN NOT NULL DEFAULT FALSE,
    block_reason TEXT,
    retrieved_chunks JSONB NOT NULL DEFAULT '[]'::jsonb,
    llm_raw_output TEXT,
    sanitized_output TEXT,
    tokens_consumed INTEGER NOT NULL DEFAULT 0,
    token_count_estimated BOOLEAN NOT NULL DEFAULT FALSE,
    response_time_ms BIGINT NOT NULL DEFAULT 0,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_audit_logs_tenant_created
ON ai_audit_logs (tenant_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_ai_audit_logs_user_created
ON ai_audit_logs (user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_ai_audit_logs_tenant_user_created
ON ai_audit_logs (tenant_id, user_id, created_at DESC);
