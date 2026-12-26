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