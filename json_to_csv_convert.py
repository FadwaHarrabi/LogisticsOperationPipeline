# json_to_csv.py
import json, csv

with open("Data/US_States_and_Cities.json") as f:
    data = json.load(f)

with open(r"raw_state_city.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["state_name", "city_name"])
    for state, cities in data.items():
        for city in cities:
            w.writerow([state, city])