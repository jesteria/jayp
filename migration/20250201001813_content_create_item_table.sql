--
-- base table for nav tree, version, etc. ... pages, links & blog posts
--
create table content.item (
  -- item_id: a primary key
  --
  -- unique constraint won't be inherited, but any sequence or default will be.
  --
  -- rather, it's up to child tables to define what sorts of constraints they
  -- want for their implementation, (e.g. composite with a novel column).
  --
  -- we do, most likely, want to prevent duplication of item IDs *across*
  -- tables; however, we don't *know* that this will be the case for all child
  -- tables. and, actually *enforcing* this would require a constraint trigger
  -- on all child tables, (which trigger queries this table* that an inserted
  -- or updated item ID is not in use by any *other* child tables); this is
  -- entirely doable, but not ideal.
  --
  -- rather, we'll rely on the column's configuration to *generally* keep this
  -- value unique -- and, so long as we're not sharding, even an integer
  -- sequence, not to mention a uuid, should do fine.
  --
  -- moreover, there's not *necessarily* any problem at all with this value's
  -- reuse. the values of primary keys may duplicate across tables all the time.
  -- however, universal uniqueness might enable certain functionality. for this
  -- reason, to encourage uniqueness, (and to prevent human confusion upon
  -- seeing non-contiguous values within each child table), we'll use uuid here.
  --
  item_id uuid NOT NULL DEFAULT gen_random_uuid(),

  created_at timestamptz NOT NULL DEFAULT now(),

  modified_at timestamptz NOT NULL GENERATED ALWAYS AS (now()) STORED,

  -- set iff null and "published" set
  -- published_at timestamptz GENERATED ALWAYS AS (
  --   CASE
  --     WHEN published IS TRUE AND published_at IS NULL THEN now()
  --   END
  -- ) STORED,

  -- *only* "published" not set automatically
  -- (rather, set to true, or left null i.e. false)
  -- TODO: let's try with just published_at
  -- published bool CHECK (published IS NOT FALSE),

  published_at timestamptz,

  expired_at timestamptz,
);

CREATE TRIGGER item_refuse_insert
               BEFORE INSERT
               ON content.item
               EXECUTE PROCEDURE content.abstract_refuse_insert();
