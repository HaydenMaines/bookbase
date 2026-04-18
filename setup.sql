CREATE TABLE author (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , uuid UUID NOT NULL DEFAULT uuidv7()/*
  , public_id TEXT NOT NULL DEFAULT (uuid)  --uses sqids*/
  , name TEXT NOT NULL CHECK (name <> '')
  , sortable_name TEXT CHECK (sortable_name <> '')
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);
CREATE INDEX ix_author_name ON author (name);
CREATE INDEX ix_author_sortable_name ON author (sortable_name);

CREATE TABLE publication (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , title TEXT NOT NULL CHECK (title <> '')
  , sortable_title TEXT CHECK (sortable_title <> '')
  , authors TEXT NOT NULL DEFAULT ''
  , sortable_authors TEXT
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);
CREATE INDEX ix_publication_title ON publication (title);
CREATE INDEX ix_publication_sortable_title ON publication (sortable_title);
CREATE INDEX ix_publication_authors ON publication (authors);
CREATE INDEX ix_publication_sortable_authors ON publication (sortable_authors);

CREATE TABLE publication_author (
    publication_id INT REFERENCES publication(id) ON UPDATE CASCADE ON DELETE CASCADE
  , author_id INT REFERENCES author(id) ON UPDATE CASCADE ON DELETE CASCADE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
  , PRIMARY KEY (author_id, publication_id)
);
CREATE INDEX ix_publication_author_publication_id_author_id ON publication_author (publication_id, author_id);

CREATE TABLE series (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , title TEXT NOT NULL CHECK (title <> '')
  , sortable_title TEXT CHECK (sortable_title <> '')
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);
CREATE INDEX ix_series_title ON series (title);
CREATE INDEX ix_series_sortable_title ON series (sortable_title);

CREATE TABLE series_entry (
    series_id INT REFERENCES series(id) ON UPDATE CASCADE ON DELETE CASCADE
  , publication_id INT REFERENCES publication(id) ON UPDATE CASCADE ON DELETE CASCADE
  , position INT NOT NULL CHECK (position > 0)
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
  , PRIMARY KEY (series_id, publication_id)
  , UNIQUE (is_active, series_id, position)
);

CREATE TABLE location (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , name TEXT NOT NULL UNIQUE CHECK (name <> '')
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);
CREATE INDEX ix_location_name ON location (name);

CREATE TABLE bookcase (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , name TEXT NOT NULL CHECK (name <> '')
  , location_id INT NOT NULL REFERENCES location(id) ON UPDATE CASCADE ON DELETE CASCADE
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
  , UNIQUE (location_id, name)
  , UNIQUE (location_id, id)
);

CREATE TABLE bookshelf (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , name TEXT NOT NULL CHECK (name <> '')
  , bookcase_id INT
  , bookcase_position INT
  , location_id INT NOT NULL REFERENCES location(id) ON UPDATE CASCADE ON DELETE CASCADE
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
  , UNIQUE (bookcase_id, bookcase_position)
  , UNIQUE (bookcase_id, name)
  , UNIQUE (id, bookcase_id, location_id)
  , FOREIGN KEY (location_id, bookcase_id) REFERENCES bookcase(location_id, id) ON UPDATE CASCADE ON DELETE CASCADE
  , CHECK ((bookcase_id IS NULL AND bookcase_position IS NULL) OR (bookcase_id IS NOT NULL and bookcase_position IS NOT NULL))
);

CREATE TABLE section (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , name TEXT NOT NULL CHECK (name <> '')
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);

CREATE TABLE book (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , publication_id INT NOT NULL REFERENCES publication(id) ON UPDATE CASCADE ON DELETE CASCADE
  , bookshelf_id INT
  , bookcase_id INT
  , location_id INT
  , section_id INT REFERENCES section(id) ON UPDATE CASCADE ON DELETE CASCADE
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
  , FOREIGN KEY (location_id) REFERENCES location(id) ON UPDATE CASCADE ON DELETE CASCADE
  , FOREIGN KEY (bookcase_id, location_id) REFERENCES bookcase(location_id, id) ON UPDATE CASCADE ON DELETE CASCADE
  , FOREIGN KEY (bookshelf_id, bookcase_id, location_id) REFERENCES bookshelf(id, bookcase_id, location_id) ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE genre (
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY
  , name TEXT NOT NULL CHECK (name <> '')
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);
INSERT INTO genre (name) VALUES
    ("Non-Fiction")
  , ("Mystery")
  , ("Thriller")
  , ("Romance")
  , ("Science Fiction")
  , ("Fantasy")
;

CREATE TABLE publication_genre (
    genre_id INT NOT NULL REFERENCES genre(id)
  , publication_id INT NOT NULL REFERENCES publication(id)
  , is_active BOOLEAN NOT NULL DEFAULT TRUE
  , created_at TIMESTAMP NOT NULL DEFAULT NOW()
  , updated_at TIMESTAMP NOT NULL DEFAULT NOW()
  , CHECK (updated_at >= created_at)
);