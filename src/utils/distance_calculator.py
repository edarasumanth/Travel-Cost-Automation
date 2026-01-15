import os
import requests
from dotenv import load_dotenv

# Load .env file
load_dotenv()

GOOGLE_API_KEY = os.getenv("GOOGLE_MAPS_API_KEY")


def calculate_distance(source_address, destination_address):

    if not GOOGLE_API_KEY:
        return "API KEY MISSING"

    if not source_address or not destination_address:
        return "Missing Address"

    url = "https://maps.googleapis.com/maps/api/distancematrix/json"

    params = {
        "origins": source_address,
        "destinations": destination_address,
        "units": "metric",
        "key": GOOGLE_API_KEY,
    }

    try:
        response = requests.get(url, params=params, timeout=10)
        data = response.json()

        if data.get("status") != "OK":
            return f"API ERROR: {data.get('status')}"

        element = data["rows"][0]["elements"][0]

        if element.get("status") != "OK":
            return f"ADDRESS ERROR: {element.get('status')}"

        distance_km = element["distance"]["value"] / 1000
        return round(distance_km, 2)

    except requests.exceptions.Timeout:
        return "API TIMEOUT"
    except Exception as e:
        return f"ERROR: {str(e)}"
