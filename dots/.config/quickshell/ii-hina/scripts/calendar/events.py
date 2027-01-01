#!/usr/bin/env python3
"""Read events from calendar files and links (iCalendar, .ics).

The sources come as a JSON list on the first line of stdin, because private calendar
links work like passwords and arguments are visible to other programs.
Prints {"<source number>": {"events": [...]} or {"error": "..."}}.
"""
import calendar
import concurrent.futures
import json
import re
import signal
import sys
import urllib.error
import urllib.request
from datetime import date, datetime, time, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

DAYS = ["MO", "TU", "WE", "TH", "FR", "SA", "SU"]
MAX_SIZE = 20_000_000
NOW = datetime.now()
WINDOW = (NOW - timedelta(days=62), NOW + timedelta(days=400))


def load(source):
    if re.match(r"(https?|webcals?)://", source, re.I):
        url = re.sub(r"^webcals?://", "https://", source, flags=re.I)
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (calendar reader)"})
        with urllib.request.urlopen(request, timeout=20) as response:
            data = response.read(MAX_SIZE + 1)
    else:
        with open(Path(source.removeprefix("file://")).expanduser(), "rb") as file:
            data = file.read(MAX_SIZE + 1)
    if len(data) > MAX_SIZE:
        raise ValueError("The calendar is too big")
    text = data.decode("utf-8-sig", "replace")
    if "BEGIN:VCALENDAR" not in text[:2000].upper():
        raise ValueError("This isn't a calendar")
    return text


def components(text):
    """Each VEVENT as {name: [(parameters, value), ...]}."""
    event, nested = None, 0
    for line in re.sub(r"\r?\n[ \t]", "", text).splitlines():
        match = re.match(r'([A-Za-z0-9-]+)((?:;[^=:;]+=(?:"[^"]*"|[^":;]*))*):(.*)$', line)
        if not match:
            continue
        name, parameters, value = match[1].upper(), match[2], match[3]
        if name == "BEGIN":
            if value.upper() == "VEVENT":
                event, nested = {}, 0
            else:
                nested += 1  # Reminders inside an event have their own fields
        elif name == "END":
            if value.upper() == "VEVENT" and event is not None:
                yield event
                event = None
            else:
                nested = max(0, nested - 1)
        elif event is not None and not nested:
            pairs = re.findall(r';([^=:;]+)=("[^"]*"|[^":;]*)', parameters)
            event.setdefault(name, []).append(({key.upper(): item.strip('"') for key, item in pairs}, value))


def unescape(value):
    return re.sub(r"\\(.)", lambda match: "\n" if match[1] in "nN" else match[1], value).strip()


def moment(parameters, value):
    """(local time without zone, zone or None for the computer's own, whole day?)"""
    value = value.strip()
    if parameters.get("VALUE") == "DATE" or re.fullmatch(r"\d{8}", value):
        return datetime.strptime(value[:8], "%Y%m%d"), None, True
    parsed = datetime.strptime(value.rstrip("Z"), "%Y%m%dT%H%M%S")
    if value.endswith("Z"):
        return parsed, timezone.utc, False
    try:
        return parsed, ZoneInfo(parameters["TZID"]) if "TZID" in parameters else None, False
    except Exception:  # Names only Outlook knows: treat as local time
        return parsed, None, False


def to_local(when, zone):
    return when if zone is None else when.replace(tzinfo=zone).astimezone().replace(tzinfo=None)


def duration(value):
    match = re.fullmatch(r"([+-]?)P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?", value.strip())
    if not match:
        return timedelta(0)
    weeks, days, hours, minutes, seconds = (int(part or 0) for part in match.groups()[1:])
    return timedelta(weeks=weeks, days=days, hours=hours, minutes=minutes, seconds=seconds)


def month_days(year, month, rule, default):
    """Days of one month that fit BYMONTHDAY and BYDAY."""
    length = calendar.monthrange(year, month)[1]
    days = set(range(1, length + 1))
    if not rule["monthday"] and not rule["day"]:
        return [default] if default <= length else []
    if rule["monthday"]:
        days &= {day if day > 0 else length + 1 + day for day in rule["monthday"]}
    if rule["day"]:
        fitting = set()
        for position, weekday in rule["day"]:
            same = [day for day in range(1, length + 1) if date(year, month, day).weekday() == weekday]
            if position == 0:
                fitting |= set(same)
            elif abs(position) <= len(same):
                fitting.add(same[position - 1 if position > 0 else position])
        days &= fitting
    return sorted(days)


def occurrences(start, text, zone, whole_day, until_end):
    """Start times of a repeating event, in its own time zone."""
    fields = dict(part.upper().split("=", 1) for part in text.strip().split(";") if "=" in part)
    frequency = fields.get("FREQ")
    numbers = lambda name: [int(item) for item in fields.get(name, "").split(",") if item]
    rule = {"monthday": numbers("BYMONTHDAY"), "month": numbers("BYMONTH"),
            "day": [(int(item[:-2] or 0), DAYS.index(item[-2:])) for item in fields.get("BYDAY", "").split(",") if item]}
    positions = numbers("BYSETPOS")
    step = max(1, int(fields.get("INTERVAL", 1)))
    left = int(fields["COUNT"]) if "COUNT" in fields else None
    until = until_end
    if "UNTIL" in fields:
        last, last_zone, last_whole = moment({}, fields["UNTIL"])
        if last_zone is not None and not whole_day:
            last = last.replace(tzinfo=last_zone).astimezone(zone).replace(tzinfo=None)
        if last_whole:
            last = datetime.combine(last, time.max)
        until = min(until, last)
    if frequency not in ("DAILY", "WEEKLY", "MONTHLY", "YEARLY") or "BYYEARDAY" in fields or "BYWEEKNO" in fields:
        yield start  # Rare rules: at least show the first one
        return

    first = start.date()
    week_start = DAYS.index(fields.get("WKST", "MO"))
    period = 0
    while True:
        if frequency == "DAILY":
            begin = first + timedelta(days=period * step)
            days = [begin]
        elif frequency == "WEEKLY":
            begin = first - timedelta(days=(first.weekday() - week_start) % 7) + timedelta(weeks=period * step)
            wanted = {weekday for _, weekday in rule["day"]} or {first.weekday()}
            days = [day for day in (begin + timedelta(days=i) for i in range(7)) if day.weekday() in wanted]
        elif frequency == "MONTHLY":
            index = first.year * 12 + first.month - 1 + period * step
            begin = date(index // 12, index % 12 + 1, 1)
            days = [begin.replace(day=day) for day in month_days(begin.year, begin.month, rule, first.day)]
        else:
            begin = date(first.year + period * step, 1, 1)
            months = sorted(rule["month"]) or ([first.month] if not rule["day"] and not rule["monthday"] else range(1, 13))
            if rule["day"] and not rule["month"] and any(position for position, _ in rule["day"]):
                months = [first.month]  # Positions within a whole year are rare
            days = [date(begin.year, month, day) for month in months for day in month_days(begin.year, month, rule, first.day)]
        if datetime.combine(begin, time.min) > until:
            return
        if rule["month"]:
            days = [day for day in days if day.month in rule["month"]]
        if frequency == "DAILY":
            if rule["day"]:
                days = [day for day in days if day.weekday() in {weekday for _, weekday in rule["day"]}]
            if rule["monthday"]:
                days = [day for day in days if day.day in rule["monthday"]
                        or day.day - calendar.monthrange(day.year, day.month)[1] - 1 in rule["monthday"]]
        if positions:
            days = sorted({days[position - 1 if position > 0 else position] for position in positions if abs(position) <= len(days)})
        for day in days:
            when = datetime.combine(day, start.time())
            if when < start:
                continue
            if when > until or left == 0:
                return
            yield when
            if left is not None:
                left -= 1
        period += 1


def expand(text):
    events, moved = [], set()
    parts = list(components(text))
    for part in parts:  # Single dates that were moved or cancelled replace the repeated one
        if "RECURRENCE-ID" in part:
            when, zone, _ = moment(*part["RECURRENCE-ID"][0])
            moved.add((part.get("UID", [({}, "")])[0][1], to_local(when, zone)))

    for part in parts:
        try:
            if "DTSTART" not in part or part.get("STATUS", [({}, "")])[0][1].upper() == "CANCELLED":
                continue
            start, zone, whole_day = moment(*part["DTSTART"][0])
            if "DTEND" in part:
                end, end_zone, _ = moment(*part["DTEND"][0])
                length = end - start if whole_day else to_local(end, end_zone) - to_local(start, zone)
            elif "DURATION" in part:
                length = duration(part["DURATION"][0][1])
            else:
                length = timedelta(days=1) if whole_day else timedelta(0)
            length = max(length, timedelta(0))

            repeats = "RRULE" in part and "RECURRENCE-ID" not in part
            starts = set(occurrences(start, part["RRULE"][0][1], zone, whole_day, WINDOW[1] + timedelta(days=1)) if repeats else [start])
            starts = {to_local(when, zone) for when in starts}
            for name, change in (("RDATE", starts.add), ("EXDATE", starts.discard)):
                for parameters, values in part.get(name, []):
                    for value in values.split(","):
                        if "/" not in value:
                            when, other_zone, _ = moment(parameters, value)
                            change(to_local(when, other_zone))
            uid = part.get("UID", [({}, "")])[0][1]
            for when in starts:
                if "RECURRENCE-ID" not in part and (uid, when) in moved:
                    continue
                if when + length < WINDOW[0] or when > WINDOW[1]:
                    continue
                events.append({
                    "title": unescape(part.get("SUMMARY", [({}, "")])[0][1])[:200] or "?",
                    "location": unescape(part.get("LOCATION", [({}, "")])[0][1])[:200],
                    "start": int(when.timestamp() * 1000),
                    "end": int((when + length).timestamp() * 1000),
                    "allDay": whole_day,
                    "uid": uid,
                })
        except (ValueError, KeyError, IndexError, OverflowError):
            continue  # One broken event shouldn't hide the rest
    return sorted(events, key=lambda event: event["start"])[:5000]


def read(source):
    try:
        return {"events": expand(load(source))}
    except urllib.error.HTTPError as error:
        return {"error": f"The site answered {error.code}"}
    except ValueError as error:
        return {"error": str(error) if "calendar" in str(error) else "This isn't a valid link or file"}
    except OSError:
        return {"error": "Couldn't be reached"}  # No details, they could contain the link


if __name__ == "__main__":
    signal.alarm(60)
    sources = json.loads(sys.stdin.readline())
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        print(json.dumps({str(index): result for index, result in enumerate(pool.map(read, sources))}))
