-- MySQL 8+. Run in a new database dedicated to the DWV project.
CREATE DATABASE IF NOT EXISTS dwv_rental_market CHARACTER SET utf8mb4;
USE dwv_rental_market;

CREATE TABLE march_raw (listing_id VARCHAR(26) NOT NULL,
 governorate VARCHAR(50) NOT NULL, town VARCHAR(100) NOT NULL, district VARCHAR(150) NOT NULL,
 property_type VARCHAR(30) NOT NULL, price_egp DECIMAL(14,2) NOT NULL,
 size_sqm DECIMAL(10,2) NOT NULL, bedrooms INT, bathrooms INT,
 furnished VARCHAR(10), amenity_count INT, lat DECIMAL(10,7), lon DECIMAL(10,7),
 listed_date DATETIME, collected_date DATETIME NOT NULL,
 listing_age_days INT, property_group INT);
CREATE TABLE december_raw (listing_id VARCHAR(26) NOT NULL,
 governorate VARCHAR(50) NOT NULL, town VARCHAR(100) NOT NULL, district VARCHAR(150) NOT NULL,
 property_type VARCHAR(30) NOT NULL, price_egp DECIMAL(14,2) NOT NULL,
 size_sqm DECIMAL(10,2) NOT NULL, bedrooms INT, bathrooms INT,
 furnished VARCHAR(10), amenity_count INT, lat DECIMAL(10,7), lon DECIMAL(10,7),
 listed_date DATETIME, collected_date DATETIME NOT NULL,
 listing_age_days INT, property_group INT);
CREATE TABLE location (
 location_id INTEGER PRIMARY KEY AUTO_INCREMENT,
 governorate VARCHAR(50) NOT NULL, town VARCHAR(100) NOT NULL, district VARCHAR(150) NOT NULL,
 UNIQUE(governorate,town,district)
);
CREATE TABLE listing (
 observation_id INTEGER PRIMARY KEY AUTO_INCREMENT,
 listing_id VARCHAR(26) NOT NULL, location_id INT NOT NULL,
 property_type VARCHAR(30) NOT NULL, price_egp DECIMAL(14,2) NOT NULL,
 size_sqm DECIMAL(10,2) NOT NULL, bedrooms INT, bathrooms INT, furnished VARCHAR(10),
 amenity_count INT, lat DECIMAL(10,7), lon DECIMAL(10,7),
 listed_date DATETIME, collected_date DATETIME NOT NULL, listing_age_days INT, property_group INT,
 UNIQUE(listing_id,collected_date), FOREIGN KEY(location_id) REFERENCES location(location_id)
);
