-- 容器首次初始化 PostgreSQL 18 / TimescaleDB 扩展。
-- roaringbitmap 扩展在 timescaledb-ha 镜像中按需启用，若镜像未预装则保留优雅提示不中断初始化。
CREATE EXTENSION IF NOT EXISTS timescaledb;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'roaringbitmap') THEN
        CREATE EXTENSION IF NOT EXISTS roaringbitmap;
    ELSE
        RAISE NOTICE 'roaringbitmap unavailable, using Go roaring bitmap BYTEA storage';
    END IF;
END $$;
