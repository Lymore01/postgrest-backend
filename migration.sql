CREATE SCHEMA api;

CREATE TABLE api.students (
    id SERIAL PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL
);

INSERT INTO api.students (first_name, last_name) VALUES ('john', 'doe'), ('ada', 'lovelace');

CREATE ROLE web_anon NOLOGIN;
GRANT USAGE ON SCHEMA api to web_anon;
GRANT SELECT ON ALL TABLES IN SCHEMA api TO web_anon;

-- create an authenticate roles
CREATE ROLE authenticated_user NOLOGIN;
GRANT USAGE ON SCHEMA api TO authenticated_user;
GRANT ALL ON ALL TABLES IN SCHEMA api to authenticated_user;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA api TO authenticated_user;

-- create an authenticator role that postgREST will use to connect to the database
CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD 'authenticator_pass';
GRANT web_anon TO authenticator;
GRANT authenticated_user TO authenticator;

-- super admin role for testing
CREATE ROLE super_admin NOLOGIN;
GRANT USAGE ON SCHEMA api TO super_admin;
GRANT ALL ON ALL TABLES IN SCHEMA api TO super_admin;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA api TO super_admin;
GRANT super_admin TO authenticator;
ALTER DEFAULT PRIVILEGES IN SCHEMA api GRANT SELECT ON TABLES TO web_anon;

-- super admin policy
CREATE POLICY "Allow super admin to view all records" ON api.students
    FOR ALL
    TO super_admin
    USING (true)
    WITH CHECK (true);

-- policies
ALTER TABLE api.students ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow authenticated users to view their own records" ON api.students
    FOR ALL
    TO authenticated_user
    USING (id = (SELECT current_setting('request.jwt.claims', true)::json->>'sub')::integer)
    WITH CHECK (id = (SELECT current_setting('request.jwt.claims', true)::json->>'sub')::integer);

-- functions for rpc
CREATE OR REPLACE FUNCTION api.get_student_by_id(student_id integer)
RETURNS SETOF api.students
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT * FROM api.students WHERE id = student_id;
$$;

GRANT EXECUTE ON FUNCTION api.get_student_by_id(integer)
    TO web_anon, authenticated_user, super_admin;
