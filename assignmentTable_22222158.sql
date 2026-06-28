-- Hasan Zaki Rizvi
-- 22222158

DROP TABLE IF EXISTS PersonNomination;
DROP TABLE IF EXISTS FilmNomination;
DROP TABLE IF EXISTS EditionCategory;
DROP TABLE IF EXISTS Edition;
DROP TABLE IF EXISTS AwardCategory;
DROP TABLE IF EXISTS Person;
DROP TABLE IF EXISTS Film;
DROP TABLE IF EXISTS Festival;

CREATE TABLE Festival(
  festival_id   INT          PRIMARY KEY AUTO_INCREMENT,
  name          VARCHAR(120) NOT NULL,
  founded_year  SMALLINT,
  description   VARCHAR(600),
  location      VARCHAR(120)
);

CREATE TABLE Edition(
  festival_id INT      NOT NULL,
  year        SMALLINT NOT NULL,
  start_date  DATE     NOT NULL,
  CONSTRAINT pk_edition PRIMARY KEY (festival_id, year),
  CONSTRAINT fk_edition_festival
    FOREIGN KEY (festival_id)
    REFERENCES Festival(festival_id)
      ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE AwardCategory(
  category_id INT          PRIMARY KEY AUTO_INCREMENT,
  name        VARCHAR(120) NOT NULL
);

CREATE TABLE Film(
  film_id      INT           PRIMARY KEY AUTO_INCREMENT,
  title        VARCHAR(160)  NOT NULL,
  release_year SMALLINT      NOT NULL,
  runtime_min  SMALLINT      NOT NULL
);

CREATE TABLE Person(
  person_id  INT          PRIMARY KEY AUTO_INCREMENT,
  first_name VARCHAR(80)  NOT NULL,
  last_name  VARCHAR(80)  NOT NULL,
  birth_date DATE,
  gender     VARCHAR(20)
);

CREATE TABLE EditionCategory(
  festival_id INT      NOT NULL,
  year        SMALLINT NOT NULL,
  category_id INT      NOT NULL,
  CONSTRAINT pk_editioncategory PRIMARY KEY (festival_id, year, category_id),
  CONSTRAINT fk_ec_edition
    FOREIGN KEY (festival_id, year)
    REFERENCES Edition(festival_id, year)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ec_category
    FOREIGN KEY (category_id)
    REFERENCES AwardCategory(category_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE FilmNomination(
  fnomination_id INT      PRIMARY KEY AUTO_INCREMENT,
  festival_id    INT      NOT NULL,
  year           SMALLINT NOT NULL,
  category_id    INT      NOT NULL,
  film_id        INT      NOT NULL,
  is_winner      BOOLEAN  NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_fn_ec
    FOREIGN KEY (festival_id, year, category_id)
    REFERENCES EditionCategory(festival_id, year, category_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_fn_film
    FOREIGN KEY (film_id)
    REFERENCES Film(film_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
);