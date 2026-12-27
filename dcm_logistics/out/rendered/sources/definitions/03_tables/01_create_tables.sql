-- ============ DIMENSION TABLES ============

DEFINE TABLE logistics.logistics.drivers (
  driver_id             VARCHAR PRIMARY KEY,
  first_name            VARCHAR,
  last_name             VARCHAR,
  hire_date             DATE,
  termination_date      DATE,
  license_number        VARCHAR,
  license_state         VARCHAR,
  date_of_birth         DATE,
  home_terminal         VARCHAR,
  employment_status     VARCHAR,
  cdl_class             VARCHAR,
  years_experience      NUMBER
);

DEFINE TABLE logistics.logistics.trucks (
  truck_id              VARCHAR PRIMARY KEY,
  unit_number           VARCHAR,
  make                  VARCHAR,
  model_year            INT,
  vin                   VARCHAR,
  acquisition_date      DATE,
  acquisition_mileage   INT,
  fuel_type             VARCHAR,
  tank_capacity_gallons INT,
  status                VARCHAR,
  home_terminal         VARCHAR
);

DEFINE TABLE logistics.logistics.trailers (
  trailer_id            VARCHAR PRIMARY KEY,
  trailer_number        VARCHAR,
  trailer_type          VARCHAR,
  length_feet           INT,
  model_year            INT,
  vin                   VARCHAR,
  acquisition_date      DATE,
  status                VARCHAR,
  current_location      VARCHAR
);

DEFINE TABLE logistics.logistics.customers (
  customer_id              VARCHAR PRIMARY KEY,
  customer_name            VARCHAR,
  customer_type            VARCHAR,
  credit_terms_days        INT,
  primary_freight_type     VARCHAR,
  account_status           VARCHAR,
  contract_start_date      DATE,
  annual_revenue_potential NUMBER(14,2)
);

DEFINE TABLE logistics.logistics.facilities (
  facility_id           VARCHAR PRIMARY KEY,
  facility_name         VARCHAR,
  facility_type         VARCHAR,
  city                  VARCHAR,
  state                 VARCHAR,
  latitude              NUMBER(9,6),
  longitude             NUMBER(9,6),
  dock_doors            INT,
  capacity              VARCHAR
);

DEFINE TABLE logistics.logistics.routes (
  route_id               VARCHAR PRIMARY KEY,
  origin_city            VARCHAR,
  origin_state           VARCHAR,
  destination_city       VARCHAR,
  destination_state      VARCHAR,
  typical_distance_miles NUMBER(8,2),
  base_rate_per_mile     NUMBER(8,2),
  fuel_surcharge_rate    NUMBER(8,2),
  typical_transit_days   NUMBER(6,4)
);

-- ============ TRANSACTION TABLES ============

DEFINE TABLE logistics.logistics.loads (
  load_id               VARCHAR PRIMARY KEY,
  customer_id           VARCHAR REFERENCES logistics.logistics.customers (customer_id),
  route_id              VARCHAR REFERENCES logistics.logistics.routes (route_id),
  load_date             DATE,
  load_type             VARCHAR,
  weight_lbs            NUMBER(10,2),
  pieces                INT,
  revenue               NUMBER(12,2),
  fuel_surcharge        NUMBER(10,2),
  accessorial_charges   NUMBER(10,2),
  load_status           VARCHAR,
  booking_type          VARCHAR
);

DEFINE TABLE logistics.logistics.trips (
  trip_id               VARCHAR PRIMARY KEY,
  load_id               VARCHAR REFERENCES logistics.logistics.loads (load_id),
  driver_id             VARCHAR REFERENCES logistics.logistics.drivers (driver_id),
  truck_id              VARCHAR REFERENCES logistics.logistics.trucks (truck_id),
  trailer_id            VARCHAR REFERENCES logistics.logistics.trailers (trailer_id),
  dispatch_date         TIMESTAMP_NTZ,
  actual_distance_miles NUMBER(8,2),
  actual_duration_hours NUMBER(8,2),
  fuel_gallons_used     NUMBER(8,2),
  average_mpg           NUMBER(5,2),
  idle_time_hours       NUMBER(8,2),
  trip_status           VARCHAR
);

DEFINE TABLE logistics.logistics.fuel_purchases (
  fuel_purchase_id      VARCHAR PRIMARY KEY,
  trip_id               VARCHAR REFERENCES logistics.logistics.trips (trip_id),
  truck_id              VARCHAR REFERENCES logistics.logistics.trucks (truck_id),
  driver_id             VARCHAR REFERENCES logistics.logistics.drivers (driver_id),
  purchase_date         TIMESTAMP_NTZ,
  location_city         VARCHAR,
  location_state        VARCHAR,
  gallons               NUMBER(8,2),
  price_per_gallon      NUMBER(6,3),
  total_cost            NUMBER(10,2),
  fuel_card_number      VARCHAR
);

DEFINE TABLE logistics.logistics.maintenance_records (
  maintenance_id        VARCHAR PRIMARY KEY,
  truck_id              VARCHAR REFERENCES logistics.logistics.trucks (truck_id),
  maintenance_date      DATE,
  maintenance_type      VARCHAR,
  odometer_reading      INT,
  labor_hours           NUMBER(8,2),
  labor_cost            NUMBER(10,2),
  parts_cost            NUMBER(10,2),
  total_cost            NUMBER(10,2),
  facility_location     VARCHAR,
  downtime_hours        NUMBER(8,2),
  service_description   VARCHAR
);

DEFINE TABLE logistics.logistics.delivery_events (
  event_id              VARCHAR PRIMARY KEY,
  load_id               VARCHAR REFERENCES logistics.logistics.loads (load_id),
  trip_id               VARCHAR REFERENCES logistics.logistics.trips (trip_id),
  event_type            VARCHAR,
  facility_id           VARCHAR REFERENCES logistics.logistics.facilities (facility_id),
  scheduled_datetime    TIMESTAMP_NTZ,
  actual_datetime       TIMESTAMP_NTZ,
  detention_minutes     INT,
  on_time_flag          BOOLEAN,
  location_city         VARCHAR,
  location_state        VARCHAR
);

DEFINE TABLE logistics.logistics.safety_incidents (
  incident_id           VARCHAR PRIMARY KEY,
  trip_id               VARCHAR REFERENCES logistics.logistics.trips (trip_id),
  truck_id              VARCHAR REFERENCES logistics.logistics.trucks (truck_id),
  driver_id             VARCHAR REFERENCES logistics.logistics.drivers (driver_id),
  incident_date         TIMESTAMP_NTZ,
  incident_type         VARCHAR,
  location_city         VARCHAR,
  location_state        VARCHAR,
  at_fault_flag         BOOLEAN,
  injury_flag           BOOLEAN,
  vehicle_damage_cost   NUMBER(12,2),
  cargo_damage_cost     NUMBER(12,2),
  claim_amount          NUMBER(12,2),
  preventable_flag      BOOLEAN,
  description           VARCHAR
);

-- ============ AGGREGATED TABLES ============

DEFINE TABLE logistics.logistics.driver_monthly_metrics (
  driver_id             VARCHAR REFERENCES logistics.logistics.drivers (driver_id),
  month                 DATE,
  trips_completed       INT,
  total_miles           NUMBER(10,2),
  total_revenue         NUMBER(12,2),
  average_mpg           NUMBER(5,2),
  total_fuel_gallons    NUMBER(8,2),
  on_time_delivery_rate NUMBER(8,4),
  average_idle_hours    NUMBER(8,4),
  PRIMARY KEY (driver_id, month)
);

DEFINE TABLE logistics.logistics.truck_utilization_metrics (
  truck_id              VARCHAR REFERENCES logistics.logistics.trucks (truck_id),
  month                 DATE,
  trips_completed       INT,
  total_miles           NUMBER(10,2),
  total_revenue         NUMBER(12,2),
  average_mpg           NUMBER(5,2),
  maintenance_event     NUMBER(10,2),
  maintenance_cost      NUMBER(10,2),
  downtime_hours        NUMBER(8,2),
  utilization_rate      NUMBER(8,4),
  PRIMARY KEY (truck_id, month)
);