-- MITP5353 Module 03: compact synthetic campus dataset
-- Run in an existing PostGIS-enabled database.
-- Demonstration coordinates are illustrative, not surveyed UTeM locations.
CREATE EXTENSION IF NOT EXISTS postgis;
DROP TABLE IF EXISTS bus_stop, building, road, parking_area, campus CASCADE;
CREATE TABLE campus (campus_id integer PRIMARY KEY, name text, geom geometry(Polygon,3375));
CREATE TABLE building (building_id integer PRIMARY KEY, name text, type text, floors integer, geom geometry(Polygon,3375));
CREATE TABLE bus_stop (stop_id integer PRIMARY KEY, name text, geom geometry(Point,3375));
CREATE TABLE road (road_id integer PRIMARY KEY, road_name text, geom geometry(LineString,3375));
CREATE TABLE parking_area (parking_id integer PRIMARY KEY, name text, capacity integer, geom geometry(Polygon,3375));
-- Generate projected metric geometries from WGS84 longitude/latitude.
INSERT INTO campus VALUES (1,'Demo Campus',ST_Transform(ST_GeomFromText('POLYGON((102.310 2.310,102.325 2.310,102.325 2.322,102.310 2.322,102.310 2.310))',4326),3375));
INSERT INTO building VALUES
(1,'Main Library','Academic',5,ST_Transform(ST_GeomFromText('POLYGON((102.314 2.315,102.3145 2.315,102.3145 2.3155,102.314 2.3155,102.314 2.315))',4326),3375)),
(2,'FTM','Academic',4,ST_Transform(ST_GeomFromText('POLYGON((102.318 2.316,102.3185 2.316,102.3185 2.3165,102.318 2.3165,102.318 2.316))',4326),3375)),
(3,'Sports Hall','Recreation',2,ST_Transform(ST_GeomFromText('POLYGON((102.321 2.319,102.3215 2.319,102.3215 2.3195,102.321 2.3195,102.321 2.319))',4326),3375));
INSERT INTO bus_stop VALUES
(1,'Library Stop',ST_Transform(ST_SetSRID(ST_MakePoint(102.3147,2.3154),4326),3375)),
(2,'FTM Stop',ST_Transform(ST_SetSRID(ST_MakePoint(102.3188,2.3163),4326),3375));
INSERT INTO road VALUES
(1,'Jalan Utama',ST_Transform(ST_GeomFromText('LINESTRING(102.312 2.314,102.323 2.320)',4326),3375));
INSERT INTO parking_area VALUES
(1,'Central Car Park',80,ST_Transform(ST_GeomFromText('POLYGON((102.316 2.314,102.3168 2.314,102.3168 2.3148,102.316 2.3148,102.316 2.314))',4326),3375));
CREATE INDEX building_gix ON building USING GIST(geom);
CREATE INDEX bus_stop_gix ON bus_stop USING GIST(geom);
CREATE INDEX road_gix ON road USING GIST(geom);
-- Example query
SELECT DISTINCT b.building_id,b.name
FROM building b JOIN bus_stop s ON ST_DWithin(b.geom,s.geom,300)
ORDER BY b.name;
