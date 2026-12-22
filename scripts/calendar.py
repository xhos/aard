import datetime as dt
import json
import sys
from urllib.request import urlopen

import icalendar
import recurring_ical_events


def stamp(moment):
    if not isinstance(moment, dt.datetime):
        moment = dt.datetime.combine(moment, dt.time())
    return int(moment.timestamp() * 1000)


def read(url, first, last):
    with urlopen(url, timeout=20) as answer:
        calendar = icalendar.Calendar.from_ical(answer.read())
    for event in recurring_ical_events.of(calendar).between(first, last):
        if event.get("STATUS") == "CANCELLED":
            continue
        start = stamp(event.start)
        yield {
            "title": str(event.get("SUMMARY", "Busy")),
            "allDay": not isinstance(event.start, dt.datetime),
            "start": start,
            "end": max(stamp(event.end), start + 1),
        }


first = dt.date.today().replace(day=1)
last = first + dt.timedelta(days=42)
with open(sys.argv[1]) as addresses:
    urls = addresses.read().split()
events = [event for url in urls for event in read(url, first, last)]
print(json.dumps(sorted(events, key=lambda event: event["start"])))
