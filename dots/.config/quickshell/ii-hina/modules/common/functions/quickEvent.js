// Turns "Dentist Friday 3pm" into an event. Anything that isn't a date or time stays in the title.
.pragma library

const WEEKDAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"];
const MONTHS = ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december"];
const DAY = "(sun(?:day)?|mon(?:day)?|tue(?:s(?:day)?)?|wed(?:nesday)?|thu(?:rs(?:day)?)?|fri(?:day)?|sat(?:urday)?)";
const MONTH = "(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)";

const weekday = text => WEEKDAYS.findIndex(day => day.startsWith(text.toLowerCase().slice(0, 3)));
const month = text => MONTHS.findIndex(name => name.startsWith(text.toLowerCase().slice(0, 3)));

// Returns { title, start (Date), allDay, repeat ("", "daily", "weekly", "monthly", "yearly") } or null
function parse(text, now) {
    let rest = ` ${String(text).trim()} `;
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    let date = null, time = null, repeat = "";
    let sameDay = false; // "Friday 3pm" on a Friday

    // Finds a phrase, removes it, and returns the match
    const take = (pattern, accept) => {
        const match = new RegExp(`(?:^|\\s)(?:on |at |from )?${pattern}(?=[\\s,.]|$)`, "i").exec(rest);
        if (!match || (accept && !accept(match))) return null;
        rest = rest.slice(0, match.index) + " " + rest.slice(match.index + match[0].length);
        return match;
    };
    const inDays = days => new Date(today.getFullYear(), today.getMonth(), today.getDate() + days);
    const nextWeekday = day => inDays((day - today.getDay() + 7) % 7 || 7);
    // Without a year, a date that's over means next year
    const dated = (year, m, d) => {
        const result = new Date(year ?? today.getFullYear(), m, d);
        if (result.getMonth() !== m) return null;
        if (year === undefined && result < today) result.setFullYear(result.getFullYear() + 1);
        return result;
    };

    let match;
    if ((match = take("(?:every|each) " + DAY + "s?"))) {
        repeat = "weekly";
        const day = weekday(match[1]);
        date = day === today.getDay() ? today : nextWeekday(day);
    } else if ((match = take("(?:every|each) (day|week|month|year)|(daily|weekly|monthly|yearly)"))) {
        repeat = { day: "daily", week: "weekly", month: "monthly", year: "yearly" }[(match[1] ?? "").toLowerCase()] ?? match[2].toLowerCase();
    }

    if ((match = take("in (\\d{1,3}|an?|one) (minute|min|hour|day|week)s?"))) {
        const amount = Number(match[1]) || 1, unit = match[2].toLowerCase();
        if (unit === "day" || unit === "week") {
            date = inDays(amount * (unit === "week" ? 7 : 1));
        } else {
            const moment = new Date(now.getTime() + amount * (unit === "hour" ? 3600000 : 60000));
            date = new Date(moment.getFullYear(), moment.getMonth(), moment.getDate());
            time = moment.getHours() * 60 + moment.getMinutes();
        }
    }
    if (!date && (match = take("(\\d{4})-(\\d{1,2})-(\\d{1,2})"))) date = dated(Number(match[1]), match[2] - 1, Number(match[3]));
    if (!date && (match = take("(\\d{1,2})(?:st|nd|rd|th)?(?: of)? " + MONTH + "(?:,? (\\d{4}))?")))
        date = dated(match[3] ? Number(match[3]) : undefined, month(match[2]), Number(match[1]));
    if (!date && (match = take(MONTH + " (\\d{1,2})(?:st|nd|rd|th)?(?:,? (\\d{4}))?")))
        date = dated(match[3] ? Number(match[3]) : undefined, month(match[1]), Number(match[2]));
    if (!date && take("(?:the )?day after tomorrow")) date = inDays(2);
    if (!date && take("(?:tomorrow|tmrw)")) date = inDays(1);
    if (!date && take("today")) date = today;
    if (!date && take("tonight")) {
        date = today;
        time = 20 * 60;
    }
    if (!date && (match = take("(next |this )?" + DAY))) {
        date = nextWeekday(weekday(match[2]));
        sameDay = weekday(match[2]) === today.getDay() && !/next/i.test(match[1] ?? "");
    }

    const clock = (hour, minute, half) => {
        hour = Number(hour);
        if (half) hour = hour % 12 + (half.toLowerCase().startsWith("p") ? 12 : 0);
        return hour * 60 + Number(minute ?? 0);
    };
    if ((match = take("(1[0-2]|0?[1-9])(?::([0-5]\\d))? ?([ap])\\.?m\\.?"))) time = clock(match[1], match[2], match[3]);
    else if ((match = take("([01]?\\d|2[0-3]):([0-5]\\d)"))) time = clock(match[1], match[2]);
    else if (take("noon")) time = 12 * 60;
    else if (take("midnight")) time = 0;
    else if ((match = /\sat (1[0-2]|[1-9])(?=[\s,.]|$)/i.exec(rest))) { // "at 3" is most likely the afternoon
        rest = rest.slice(0, match.index) + " " + rest.slice(match.index + match[0].length);
        time = (Number(match[1]) < 8 ? Number(match[1]) + 12 : Number(match[1])) * 60;
    }

    const title = rest.replace(/\s+/g, " ").replace(/^[\s,.-]+|[\s,-]+$/g, "");
    if (!title || (!date && time === null && !repeat)) return null;
    if (!date) date = today;
    if (sameDay && time !== null && new Date(today.getFullYear(), today.getMonth(), today.getDate(), 0, time) > now) date = today;
    const start = new Date(date.getFullYear(), date.getMonth(), date.getDate(), 0, time ?? 0);
    // Only a time was given, and it's over for today
    if (time !== null && start < now && date.getTime() === today.getTime()) start.setDate(start.getDate() + (repeat === "weekly" ? 7 : 1));
    return { title: title, start: start, allDay: time === null, repeat: repeat };
}
