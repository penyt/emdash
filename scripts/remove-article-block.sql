-- Removes the retired Article block type (marketing_article) from an EmDash
-- SQLite database. Stop the site first, back up data/, then run:
--   sqlite3 data/emdash.db < scripts/remove-article-block.sql
--
-- Nothing is deleted while any page still holds an Article block: remove
-- those blocks in the admin and publish first. The last query prints
-- whether the type is gone.

PRAGMA foreign_keys = ON;

SELECT 'Pages still using the Article block: ' || count(*)
FROM ec_pages
WHERE content LIKE '%"marketing_article"%';

BEGIN;

-- Drop it from every blocks field's allowed and retired lists
UPDATE _emdash_fields
SET validation = json_set(
	validation,
	'$.allowedTypes',
	(SELECT json_group_array(value) FROM json_each(validation, '$.allowedTypes') WHERE value <> 'marketing_article'),
	'$.retiredTypes',
	(SELECT json_group_array(value) FROM json_each(validation, '$.retiredTypes') WHERE value <> 'marketing_article')
)
WHERE type = 'blocks'
	AND NOT EXISTS (SELECT 1 FROM ec_pages WHERE content LIKE '%"marketing_article"%');

DELETE FROM _emdash_block_type_versions
WHERE block_type_id = (SELECT id FROM _emdash_block_types WHERE slug = 'marketing_article')
	AND NOT EXISTS (SELECT 1 FROM ec_pages WHERE content LIKE '%"marketing_article"%');

DELETE FROM _emdash_block_types
WHERE slug = 'marketing_article'
	AND NOT EXISTS (SELECT 1 FROM ec_pages WHERE content LIKE '%"marketing_article"%');

COMMIT;

SELECT CASE
	WHEN EXISTS (SELECT 1 FROM _emdash_block_types WHERE slug = 'marketing_article')
	THEN 'Article block NOT removed (still in use, see above)'
	ELSE 'Article block removed'
END;
