CREATE TABLE content.nav (
  ref text NOT NULL, -- may be blog post slug, page path, full url, or perhaps even s'thing like uuid:XXXX-... to point to another nav item
  title text NOT NULL,
) INHERITS (content.item);

CREATE TRIGGER ref_refuse_insert
               BEFORE INSERT
               ON content.nav
               EXECUTE PROCEDURE content.abstract_refuse_insert();
