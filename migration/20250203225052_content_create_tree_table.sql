CREATE SEQUENCE content.tree_rank as smallint;

CREATE TABLE content.tree (
  parent_id uuid,
  group_rank smallint not null default nextval('content.tree_rank'),
  hidden bool CHECK (hidden IS NOT FALSE),
) INHERITS (content.nav);

CREATE TRIGGER tree_refuse_insert
               BEFORE INSERT
               ON content.tree
               EXECUTE PROCEDURE content.abstract_refuse_insert();

CREATE FUNCTION content.tree_move(
  item_id tree.item_id%TYPE,
  position tree.group_rank%TYPE,
) RETURNS TABLE (
  item_id tree.item_id%TYPE,
  group_rank tree.group_rank%TYPE,
  position tree.group_rank%TYPE,
)
RETURN
  WITH branch AS (
    SELECT
      t1.item_id,
      t1.group_rank,
      ROW_NUMBER() OVER (
        ORDER BY t1.group_rank
      ) AS row_rank,
    FROM tree AS t1, tree AS branch
    WHERE branch.item_id = tree_move.item_id
      AND t1.parent_id = branch.parent_id
  ),
  item AS (
    SELECT row_rank
    FROM branch
    WHERE item_id = tree_move.item_id
  ),
  cohort AS (
    SELECT branch.*
    FROM branch, item
    WHERE branch.row_rank BETWEEN SYMMETRIC item.row_rank AND tree_move.position
  ),
  head AS (
    SELECT
      MIN(group_rank) AS group_rank,
      MIN(row_rank) AS row_rank
    FROM cohort
  ),
  with updates as (
    UPDATE tree
    SET tree.group_rank = head.group_rank - head.row_rank + CASE
      WHEN cohort.item_id = tree_move.item_id
        THEN tree_move.position
      WHEN cohort.row_rank > tree_move.position
        THEN cohort.row_rank + 1
      ELSE cohort.row_rank - 1
    END
    FROM cohort, head
    WHERE tree.item_id = cohort.item_id
    RETURNING tree.item_id, tree.group_rank
  )
  SELECT updates.item_id,
	 updates.group_rank,
	 -- FIXME: off by one?
	 head.row_rank + ROW_NUMBER() OVER (ORDER BY updates.group_rank) AS position,
  FROM updates, head
  ORDER BY group_rank;
