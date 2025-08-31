from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import random
from datetime import datetime, timedelta
from typing import Literal

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# FIXED: Renamed the parameter to 'time_range'
@app.get("/sunshine-duration")
def get_sunshine_duration(time_range: Literal['7days', '30days'] = '7days'):
    """
    Generates rich, randomized sunshine duration data for a specified range.
    """
    days_to_generate = 30 if time_range == '30days' else 7
    
    data = []
    today = datetime.now()
    days_of_week = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    # This 'range()' now correctly refers to the Python built-in function
    for i in range(days_to_generate):
        hourly_breakdown = []
        for hour in range(24):
            if 7 <= hour <= 18:
                intensity = round(random.uniform(0.2, 1.0), 2)
            else:
                intensity = round(random.uniform(0.0, 0.1), 2)
            hourly_breakdown.append(intensity)
        
        total_duration = sum(hourly_breakdown)
        date = today - timedelta(days=i)
        
        day_label = days_of_week[date.weekday()] if time_range == '7days' else date.strftime('%d')

        data.append({
            "day": day_label,
            "duration_hours": round(total_duration, 1),
            "hourly_breakdown": hourly_breakdown
        })

    historical_average = round(random.uniform(4.5, 6.0), 1)

    return {
        "source": f"Revin API (Enhanced - {time_range})",
        "last_updated": datetime.now().isoformat(),
        "daily_data": list(reversed(data)),
        "historical_average": historical_average
    }