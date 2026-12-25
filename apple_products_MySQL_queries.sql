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
(product_id, category, model_name, release_year, price, rating, color,
 storage, ram, cpu, gpu, @screen, battery_mAh, weight_grams,
 dimensions_mm, warranty, country_origin, seller_id, @stock, review_count)
SET screen_size = REPLACE(@screen, '"', ''),
in_stock = (UPPER(@stock) = 'TRUE');


SHOW VARIABLES LIKE 'secure_file_priv';

select * from products;


