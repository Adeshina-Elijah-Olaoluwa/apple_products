CREATE TABLE products (
  product_id      CHAR(7) PRIMARY KEY,
  category        VARCHAR(50),
  model_name      VARCHAR(100),
  release_year    SMALLINT,
  price           DECIMAL(10,2),
  rating          DECIMAL(2,1),
  color           VARCHAR(30),
  `storage`         VARCHAR(10),
  ram             VARCHAR(10),
  `cpu`             VARCHAR(50),
  gpu             VARCHAR(50),
  screen_size     DECIMAL(4,1),
  battery_mAh     INT,
  weight_grams    INT,
  dimensions_mm   VARCHAR(30),
  warranty        VARCHAR(20),
  country_origin  VARCHAR(60),
  seller_id       VARCHAR(10),
  in_stock        BOOLEAN,
  review_count    INT
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/apple_products_dataset_100k.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
()
SET screen_size = REPLACE(@screen, '"', ''),
in_stock = (UPPER(@stock) = 'TRUE');


CREATE TABLE products_clean LIKE products;
INSERT INTO products_clean SELECT * FROM products;


-- checking for duplicate product in the file
SELECT product_id, count(product_id) as copies
 from products_clean
 where product_id > 1
 group by product_id


--  created dimension model table and insert corresponding data values
CREATE TABLE dim_model(
  model_key INT AUTO_INCREMENT PRIMARY KEY,
  category VARCHAR(50),
  model_name VARCHAR(100),
  release_year SMALLINT
);

INSERT INTO dim_model (category, model_name, release_year)
SELECT DISTINCT category, model_name, release_year
FROM products_clean;

select * from dim_model

-- created fact listing table and added corresponding values
CREATE TABLE fact_listing(
  product_id CHAR(7) PRIMARY KEY,
  model_key INT NOT NULL,
  price DECIMAL(10,2),
  rating DECIMAL (2, 1),
  review_count INT,
  in_stock BOOLEAN,
  FOREIGN KEY (model_key) REFERENCES dim_model(model_key)
);

INSERT INTO fact_listing
select p.product_id, m.model_key, p.price, p.rating, p.review_count, p.in_stock
FROM products_clean p
JOIN dim_model m
ON p.category <=> m.category
AND p.model_name <=> m.model_name
AND p.release_year <=> m.release_year;

select * from fact_listing;

-- created dimension spec table and added corresponding values
CREATE TABLE dim_spec(
  specs_key INT AUTO_INCREMENT PRIMARY KEY,
  color VARCHAR(30), 
  storage VARCHAR(20), 
  ram VARCHAR(10), 
  cpu VARCHAR(50), 
  gpu VARCHAR(50), 
  screen_size DECIMAL(4,1), 
  battery_mAh INT, 
  weight_grams INT, 
  dimensions_mm VARCHAR(30),
  INDEX idx_specs (color, storage, ram, cpu, gpu, screen_size, battery_mAh, weight_grams, dimensions_mm)
);

INSERT INTO dim_spec (color, storage, ram, cpu, gpu, screen_size, battery_mAh, weight_grams, dimensions_mm)
SELECT DISTINCT color, storage, ram, cpu, gpu, screen_size, battery_mAh, weight_grams, dimensions_mm
FROM products_clean;

SELECT * FROM dim_spec;

-- creating other dimenson table including seller, warranty, and county
CREATE TABLE dim_seller (
  seller_key INT AUTO_INCREMENT PRIMARY KEY,
  seller_id VARCHAR(10)
);
INSERT INTO dim_seller (seller_id)
SELECT DISTINCT seller_id FROM products_clean;

CREATE TABLE dim_warranty (
  warranty_key INT AUTO_INCREMENT PRIMARY KEY,
  warranty VARCHAR(20)
);
INSERT INTO dim_warranty (warranty)
SELECT DISTINCT warranty FROM products_clean;

CREATE TABLE dim_country (
  country_key INT AUTO_INCREMENT PRIMARY KEY,
  country_origin VARCHAR(60)
);
INSERT INTO dim_country (country_origin)
SELECT DISTINCT country_origin FROM products_clean;

-- rebuilding the fact table to contain every dimension keys in dimensional tables
DROP TABLE IF EXISTS fact_listing;
CREATE TABLE fact_listing (
  product_id CHAR(7) PRIMARY KEY,
  model_key INT NOT NULL,
  specs_key INT NOT NULL,
  seller_key INT NOT NULL,
  warranty_key INT NOT NULL,
  country_key INT NOT NULL,
  price DECIMAL(10,2),
  rating DECIMAL(2,1),
  review_count INT,
  in_stock BOOLEAN,
  FOREIGN KEY (model_key) REFERENCES dim_model(model_key),
  FOREIGN KEY (specs_key) REFERENCES dim_spec(specs_key),
  FOREIGN KEY (seller_key) REFERENCES dim_seller(seller_key),
  FOREIGN KEY (warranty_key) REFERENCES dim_warranty(warranty_key),
  FOREIGN KEY (country_key) REFERENCES dim_country(country_key)
);

INSERT INTO fact_listing
SELECT p.product_id, m.model_key, s.specs_key, se.seller_key,
  w.warranty_key, c.country_key,
  p.price, p.rating, p.review_count, p.in_stock
FROM products_clean p
JOIN dim_model m
  ON p.category <=> m.category
 AND p.model_name <=> m.model_name
 AND p.release_year <=> m.release_year
JOIN dim_spec s
  ON p.color <=> s.color
 AND p.storage <=> s.storage
 AND p.ram <=> s.ram
 AND p.cpu <=> s.cpu
 AND p.gpu <=> s.gpu
 AND p.screen_size <=> s.screen_size
 AND p.battery_mAh <=> s.battery_mAh
 AND p.weight_grams <=> s.weight_grams
 AND p.dimensions_mm <=> s.dimensions_mm
JOIN dim_seller se ON p.seller_id <=> se.seller_id
JOIN dim_warranty w ON p.warranty <=> w.warranty
JOIN dim_country c ON p.country_origin <=> c.country_origin;

-- checking if the number of items from the fact table matches the original product listing table
select(select count(*) from products_clean) as clean_rows,
      (select count(*) from fact_listing) as fact_rows;
