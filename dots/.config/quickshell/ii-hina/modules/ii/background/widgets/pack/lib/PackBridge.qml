pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common

/**
 * Gives the pack's widgets what they ask of services that work differently here.
 * With "sample" on (previews in Settings) nothing is asked from the internet.
 */
Singleton {
    id: root
    property bool sample: false

    // Date and time
    readonly property date now: DateTime.clock.date
    readonly property string timeFormat: Config.options.time.format
    readonly property bool use12HourClock: /a/i.test(root.timeFormat)
    readonly property string hours: String(root.use12HourClock ? root.now.getHours() % 12 || 12 : root.now.getHours()).padStart(2, "0")
    readonly property string minutes: Qt.locale().toString(root.now, "mm")
    readonly property string seconds: Qt.locale().toString(root.now, "ss")
    readonly property string meridiem: root.use12HourClock ? Qt.locale().toString(root.now, root.timeFormat.includes("AP") ? "AP" : "ap").trim() : ""
    readonly property string dayOfMonth: Qt.locale().toString(root.now, "d")
    readonly property string dayOfMonthPadded: Qt.locale().toString(root.now, "dd")
    readonly property string dayNameShort: Qt.locale().toString(root.now, "ddd")
    readonly property string dayNameLong: Qt.locale().toString(root.now, "dddd")

    readonly property real minuteProgress: root.now.getMinutes() / 60
    readonly property real hourProgress: (root.now.getHours() % 12 + root.now.getMinutes() / 60) / 12

    // Music
    function trackLengthOf(player) {
        return player?.lengthSupported && player.length > 0 ? player.length : 0;
    }
    function hasTrackLength(player) {
        return root.trackLengthOf(player) > 0;
    }
    function trackPositionOf(player) {
        const position = Math.max(0, player?.position ?? 0);
        const length = root.trackLengthOf(player);
        return length > 0 ? Math.min(length, position) : position;
    }
    function trackProgressOf(player) {
        const length = root.trackLengthOf(player);
        return length > 0 ? root.trackPositionOf(player) / length : 0;
    }
    function seekFraction(player, fraction) {
        const length = root.trackLengthOf(player);
        if (length > 0 && player.canSeek) player.position = Math.max(0, Math.min(1, fraction)) * length;
    }
    function hasRecognizedTrack(player) {
        return Boolean(player) && (String(player.trackTitle ?? "") !== "" || String(player.trackArtist ?? "") !== "");
    }
    readonly property string artUrl: MprisController.activePlayer?.trackArtUrl ?? ""

    // To-do
    readonly property var doneTasks: Todo.list.filter(task => task.done)

    // Bluetooth
    function toggleBluetooth() {
        const adapter = BluetoothStatus.adapter;
        if (adapter) adapter.enabled = !adapter.enabled;
    }

    // Timer: ii-hina has one, theirs has a list
    readonly property var countdowns: TimerService.countdownLeft <= 0 ? [] : [{
        id: "timer", label: Translation.tr("Timer"), durationSeconds: TimerService.countdownLength,
        paused: !TimerService.countdownRunning, remaining: TimerService.countdownLeft * 1000, endsAt: 0, notified: false
    }]
    readonly property int countdownTick: TimerService.countdownLeft
    readonly property real pomodoroProgress: TimerService.pomodoroLapDuration > 0 ? 1 - TimerService.pomodoroSecondsLeft / TimerService.pomodoroLapDuration : 0
    function countdownSecondsLeft(countdown) {
        return TimerService.countdownLeft;
    }
    function formatCountdownDuration(seconds) {
        const two = value => String(value).padStart(2, "0");
        const hours = Math.floor(seconds / 3600);
        return (hours > 0 ? `${hours}:${two(Math.floor(seconds / 60) % 60)}` : `${Math.floor(seconds / 60)}`) + `:${two(seconds % 60)}`;
    }
    function removeCountdown(id) {
        TimerService.resetCountdown();
    }
    function restartCountdown(id) {
        const length = TimerService.countdownLength;
        TimerService.resetCountdown();
        root.addCountdownSeconds(length);
    }
    function toggleCountdown(id) {
        TimerService.toggleCountdown();
    }
    function extendCountdown(id, seconds) {
        TimerService.addCountdown(seconds);
    }
    function addCountdownSeconds(seconds) {
        TimerService.countdown.length = seconds;
        TimerService.toggleCountdown();
    }
    function addCountdown(minutes) {
        root.addCountdownSeconds(minutes * 60);
    }
    function draftCountdownSeconds() {
        return TimerService.countdownLength;
    }
    function startDraftCountdown() {
        TimerService.toggleCountdown();
    }
    readonly property bool focusSessionActive: false
    readonly property var focusSession: null
    readonly property int pomodoroFocusToday: FocusStats.today?.sessions ?? 0
    function skipPomodoroPhase() {
        const pomodoro = Persistent.states.timer.pomodoro;
        if (pomodoro.isBreak) pomodoro.cycle = (pomodoro.cycle + 1) % TimerService.cyclesBeforeLongBreak;
        pomodoro.isBreak = !pomodoro.isBreak;
        pomodoro.start = TimerService.getCurrentTimeInSeconds();
        TimerService.pomodoroSecondsLeft = TimerService.pomodoroLapDuration;
    }

    // Public holidays
    readonly property var byDayKey: Holidays.events
    readonly property bool holidaysOn: Holidays.country !== ""
    function holidayNameForDate(date) {
        const day = new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
        return Holidays.events.find(event => event.start === day)?.title ?? "";
    }
    function ensureYear(year) {}

    // Disk, temperature and graphics card, read only while a widget shows them
    property real diskTotal: 1
    property real diskUsed: 0
    readonly property real diskUsedPercentage: root.diskUsed / root.diskTotal
    property real cpuTemp: 0
    property real gpuUsage: 0
    property real gpuTemp: 0
    property var asked: ({})
    readonly property var wanted: ["disk", "temperature", "gpu"].filter(metric => (root.asked[metric] ?? 0) > 0)
    function requestMetric(metric, on) {
        const next = Object.assign({}, root.asked);
        next[metric] = Math.max(0, (next[metric] ?? 0) + (on ? 1 : -1));
        root.asked = next;
    }
    function requestGpuMonitoring(on) {
        root.requestMetric("gpu", on);
    }
    Timer {
        interval: Math.max(3000, Config.options.resources.updateInterval)
        running: root.wanted.length > 0 && !GlobalStates.screenLocked
        repeat: true
        triggeredOnStart: true
        onTriggered: statsProc.running = true
    }
    Process {
        id: statsProc
        command: ["bash", Quickshell.shellPath("scripts/widgets/stats.sh"), ...root.wanted]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.split("\n")) {
                    const [name, a, b] = line.split(" ");
                    if (name === "disk" && Number(a) > 0) {
                        root.diskTotal = Number(a);
                        root.diskUsed = Number(b);
                    } else if (name === "temperature") root.cpuTemp = Number(a);
                    else if (name === "gpu") {
                        root.gpuUsage = Number(a) / 100;
                        root.gpuTemp = Number(b);
                    }
                }
            }
        }
    }

    // Weather: now comes from the bar's weather, the coming days from Open-Meteo
    readonly property bool fahrenheit: Config.options.bar.weather.useUSCS
    readonly property var weather: {
        if (root.sample) return {
            uv: 3, humidity: "58%", sunrise: "6:12 AM", sunset: "7:48 PM", windDir: "NW", wCode: 116, wDesc: root.describe(116),
            city: Translation.tr("Your city"), wind: "11 km/h", precip: "0.2 mm", visib: "10 km", press: "1014 hPa",
            temp: root.fahrenheit ? "70°F" : "21°C", tempFeelsLike: root.fahrenheit ? "68°F" : "20°C", lastRefresh: ""
        };
        const data = Weather.data;
        return Object.assign({}, data, {
            wCode: Number(data.wCode) || 113, wDesc: root.describe(data.wCode), city: String(data.city || ""),
            sunrise: String(data.sunrise || "06:00"), sunset: String(data.sunset || "18:00"),
            temp: String(data.temp), tempFeelsLike: String(data.tempFeelsLike)
        });
    }
    property bool previews: false // The list of widgets is open: examples where there's nothing real yet
    property var forecast: []
    property var hourly: []
    readonly property var forecastData: root.sample || (root.previews && root.forecast.length === 0) ? root.sampleDays : root.forecast
    readonly property var hourlyData: root.sample || (root.previews && root.hourly.length === 0) ? root.sampleHours : root.hourly
    readonly property bool forecastLoading: root.forecastData.length === 0
    property bool manualRefreshPending: false
    readonly property var sampleDays: [116, 113, 122, 296, 176, 113, 116].map((code, i) => {
        const day = new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate() + i);
        const high = [21, 23, 19, 16, 18, 22, 24][i], low = [12, 13, 11, 10, 9, 12, 14][i];
        return { date: Qt.formatDate(day, "yyyy-MM-dd"), maxC: high, minC: low, maxF: Math.round(high * 1.8 + 32), minF: Math.round(low * 1.8 + 32), code: code };
    })
    readonly property var sampleHours: Array.from({ length: 16 }, (_, i) => {
        const warm = Math.round(16 + 6 * Math.sin((i % 8 - 2.5) / 8 * 2 * Math.PI));
        return { time: String(i % 8 * 300), tempC: String(warm), tempF: String(Math.round(warm * 1.8 + 32)), code: ["113", "113", "116", "116", "122", "296", "116", "113"][i % 8] };
    })

    function describe(code) {
        const names = [
            [113, Translation.tr("Clear")], [116, Translation.tr("Partly cloudy")], [119, Translation.tr("Cloudy")], [122, Translation.tr("Overcast")],
            [143, Translation.tr("Mist")], [176, Translation.tr("Patchy rain")], [179, Translation.tr("Patchy snow")], [182, Translation.tr("Sleet")],
            [200, Translation.tr("Thunder nearby")], [227, Translation.tr("Blowing snow")], [230, Translation.tr("Blizzard")], [248, Translation.tr("Fog")],
            [263, Translation.tr("Light drizzle")], [281, Translation.tr("Freezing drizzle")], [293, Translation.tr("Light rain")], [299, Translation.tr("Rain")],
            [305, Translation.tr("Heavy rain")], [311, Translation.tr("Freezing rain")], [317, Translation.tr("Sleet")], [323, Translation.tr("Light snow")],
            [329, Translation.tr("Snow")], [335, Translation.tr("Heavy snow")], [350, Translation.tr("Hail")], [353, Translation.tr("Showers")],
            [362, Translation.tr("Sleet showers")], [368, Translation.tr("Snow showers")], [374, Translation.tr("Hail")], [386, Translation.tr("Thunderstorm")]
        ];
        return names.filter(entry => entry[0] <= (Number(code) || 113)).pop()?.[1] ?? "";
    }
    function fromWmo(code) {
        const table = { 0: 113, 1: 113, 2: 116, 3: 122, 45: 248, 48: 248, 51: 266, 53: 266, 55: 266, 56: 284, 57: 284, 61: 296, 63: 302, 65: 308,
            66: 311, 67: 311, 71: 326, 73: 332, 75: 338, 77: 326, 80: 353, 81: 353, 82: 356, 85: 368, 86: 371, 95: 386, 96: 389, 99: 389 };
        return table[code] ?? 113;
    }

    readonly property bool forecastWanted: !root.sample && PackConfig.kinds.some(id => PackCatalog.forecast.includes(id))
    readonly property string city: Config.options.bar.weather.city.trim() || String(Weather.data.city || "")
    function refreshManually() {
        root.manualRefreshPending = true;
        Weather.getData();
        root.fetchForecast();
    }
    function fetchForecast() {
        if (!root.forecastWanted || forecastProc.running) return;
        const place = Weather.gpsActive && Weather.location.valid ? [String(Weather.location.lat), String(Weather.location.long)] : [root.city];
        if (place[0] === "") return root.manualRefreshPending = false;
        forecastProc.exec(["bash", Quickshell.shellPath("scripts/widgets/forecast.sh"), ...place]);
    }
    onForecastWantedChanged: forecastSoon.restart()
    onCityChanged: forecastSoon.restart()
    Timer {
        id: forecastSoon
        interval: 2000
        onTriggered: root.fetchForecast()
    }
    Timer {
        interval: root.forecast.length > 0 ? 60 * 60000 : 5 * 60000
        running: root.forecastWanted
        repeat: true
        onTriggered: root.fetchForecast()
    }
    Process {
        id: forecastProc
        stdout: StdioCollector {
            id: forecastOutput
        }
        onExited: exitCode => {
            root.manualRefreshPending = false;
            if (exitCode !== 0) return console.log("[Widgets] No forecast right now");
            try {
                const { daily, hourly } = JSON.parse(forecastOutput.text);
                const warm = value => Math.round(value), hot = value => Math.round(value * 1.8 + 32);
                root.forecast = daily.time.map((date, i) => ({
                    date: date, code: root.fromWmo(daily.weather_code[i]),
                    maxC: warm(daily.temperature_2m_max[i]), minC: warm(daily.temperature_2m_min[i]),
                    maxF: hot(daily.temperature_2m_max[i]), minF: hot(daily.temperature_2m_min[i])
                }));
                root.hourly = hourly.time.slice(0, 48).map((time, i) => ({
                    time: String(i % 24 * 100), code: String(root.fromWmo(hourly.weather_code[i])),
                    tempC: String(warm(hourly.temperature_2m[i])), tempF: String(hot(hourly.temperature_2m[i]))
                })).filter((hour, i) => i % 3 === 0);
            } catch (error) {
                console.log("[Widgets] Unusable forecast");
            }
        }
    }

    // Screen recording, only looked at while its widget is on
    property bool recording: false
    Process {
        id: recordProc
        command: ["pgrep", "-x", "wf-recorder"]
        onExited: code => root.recording = code === 0
    }
    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: !root.sample && PackConfig.kinds.includes("screen_record_pill")
        onTriggered: recordProc.running = true
    }
}
