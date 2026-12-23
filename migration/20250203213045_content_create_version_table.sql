CREATE TABLE content.version (
  version_id uuid NOT NULL DEFAULT gen_random_uuid(),
) INHERITS (content.item);

CREATE TRIGGER version_refuse_insert
               BEFORE INSERT
               ON content.version
               EXECUTE PROCEDURE content.abstract_refuse_insert();
