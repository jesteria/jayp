CREATE FUNCTION content.abstract_refuse_insert()
  RETURNS trigger AS
$func$
BEGIN
  RAISE restrict_violation
  USING
    MESSAGE = 'cannot insert into abstract base table',
    TABLE = TG_TABLE_NAME,
    SCHEMA = TG_TABLE_SCHEMA;
END
$func$  LANGUAGE plpgsql;
