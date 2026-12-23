CREATE SCHEMA content;

GRANT USAGE ON SCHEMA content TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA content TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA content TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA content TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA content GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA content GRANT ALL ON ROUTINES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA content GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
