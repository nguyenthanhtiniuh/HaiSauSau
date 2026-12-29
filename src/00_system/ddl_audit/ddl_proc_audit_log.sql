-- 1. Tạo bảng lưu lịch sử thay đổi
CREATE TABLE IF NOT EXISTS dbo.ddl_proc_audit_log (
    id              bigserial PRIMARY KEY,
    changed_at      timestamptz NOT NULL DEFAULT now(),
    session_user_nm text NOT NULL,
    current_user_nm text NOT NULL,
    client_ip       inet,
    application_nm  text,
    command_tag     text,
    object_identity text,
    query_text      text,
    new_definition  text
);

-- 2. Tạo trigger function bắt sự kiện sau khi tạo/sửa
CREATE OR REPLACE FUNCTION dbo.fn_audit_proc_ddl()
RETURNS event_trigger
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    cmd record;
    v_def text;
BEGIN
    FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
    LOOP
        IF cmd.object_type IN ('function', 'procedure') THEN
            BEGIN
                v_def := pg_get_functiondef(cmd.objid);
            EXCEPTION WHEN OTHERS THEN
                v_def := NULL;
            END;

            INSERT INTO dbo.ddl_proc_audit_log (
                session_user_nm, current_user_nm, client_ip,
                application_nm, command_tag, object_identity,
                query_text, new_definition
            )
            VALUES (
                session_user,
                current_user,
                inet_client_addr(),
                current_setting('application_name', true),
                cmd.command_tag,
                cmd.object_identity,
                current_query(),
                v_def
            );
        END IF;
    END LOOP;
END;
$$;

-- 3. Gắn Event Trigger cho CREATE/ALTER FUNCTION & PROCEDURE
CREATE EVENT TRIGGER trg_audit_proc_ddl
ON ddl_command_end
WHEN TAG IN (
    'CREATE FUNCTION', 'ALTER FUNCTION',
    'CREATE PROCEDURE', 'ALTER PROCEDURE'
)
EXECUTE FUNCTION dbo.fn_audit_proc_ddl();