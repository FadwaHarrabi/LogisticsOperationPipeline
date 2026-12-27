COPY INTO drivers
FROM @logistics_stage/drivers/
FILES = ('drivers.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');

COPY INTO trucks
FROM @logistics_stage/trucks/
FILES = ('trucks.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');

COPY INTO trailers
FROM @logistics_stage/trailers/
FILES = ('trailers.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');


COPY INTO customers
FROM @logistics_stage/customers/
FILES = ('customers.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');


COPY INTO facilities
FROM @logistics_stage/facilities/
FILES = ('facilities.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');

COPY INTO routes
FROM @logistics_stage/routes/
FILES = ('routes.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');


COPY INTO loads
FROM @logistics_stage/loads/
FILES = ('loads.csv')
FILE_FORMAT = (FORMAT_NAME = 'dms_csv_ff');

COPY INTO trips
FROM @logistics_stage/trips/
FILES=('trips.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');


COPY INTO fuel_purchases
FROM @logistics_stage/fuel_purchases/
FILES=('fuel_purchases.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');

COPY INTO maintenance_records
FROM @logistics_stage/maintenance_records/
FILES=('maintenance_records.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');

COPY INTO delivery_events
FROM @logistics_stage/delivery_events/
FILES=('delivery_events.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');

COPY INTO safety_incidents
FROM @logistics_stage/safety_incidents/
FILES=('safety_incidents.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');

COPY INTO driver_monthly_metrics
FROM @logistics_stage/driver_monthly_metrics/
FILES=('driver_monthly_metrics.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff');

COPY INTO truck_utilization_metrics
FROM @logistics_stage/truck_utilization_metrics/
FILES=('truck_utilization_metrics.csv')
FILE_FORMAT=(FORMAT_NAME='dms_csv_ff')