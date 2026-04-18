CREATE VIEW authors AS
  SELECT
      author.id AS "Author ID"
    , author.name AS Name
    , author.created_at AS "Created At"
    , author.updated_at AS "Updated At"
  FROM
    author
  WHERE 1=1
    and author.is_active IS TRUE
  ORDER BY
    author.sortable_name
;

CREATE VIEW publications AS
  SELECT
      

CREATE VIEW books AS
  SELECT
      publication.

CREATE VIEW locations

CREATE VIEW serieses

CREATE VIEW bookcases

CREATE VIEW bookshelves

CREATE VIEW genres