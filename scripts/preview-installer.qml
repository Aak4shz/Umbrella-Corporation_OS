import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Shapes

Window {
    id: root
    width: 1040
    height: 680
    minimumWidth: 960
    minimumHeight: 620
    visible: true
    title: "Umbrella OS — Calamares System Installer (Red Queen Edition)"
    color: "#0a0202"

    // ========================================================================
    // GLOBAL KEYBOARD SHORTCUTS
    // ========================================================================
    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
    Shortcut {
        sequence: "F11"
        onActivated: {
            root.visibility = (root.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen)
        }
    }
    Shortcut { sequence: "1"; onActivated: root.goToSection(0) }
    Shortcut { sequence: "2"; onActivated: root.goToSection(1) }
    Shortcut { sequence: "3"; onActivated: root.goToSection(2) }
    Shortcut { sequence: "4"; onActivated: root.goToSection(3) }
    Shortcut { sequence: "5"; onActivated: root.goToSection(4) }
    Shortcut { sequence: "6"; onActivated: root.goToSection(5) }
    Shortcut { sequence: "7"; onActivated: root.goToSection(6) }
    Shortcut { sequence: "8"; onActivated: root.goToSection(7) }

    // ========================================================================
    // STATE PROPERTIES & TWO-WAY FORM MODEL
    // ========================================================================
    property int currentSectionIndex: 0
    property int totalSectionsCount: 8

    // Installer Steps definition
    property var stepNames: [
        "Welcome", "Location", "Keyboard", "Partitions",
        "Users", "Summary", "Install", "Finish"
    ]

    // Form data: Section 1 (Welcome)
    property string selectedLanguage: "American English (en_US)"
    property var languageOptions: [
        "American English (en_US)",
        "British English (en_GB)",
        "Hindi (hi_IN)",
        "Deutsch (de_DE)",
        "Français (fr_FR)",
        "Español (es_ES)",
        "日本語 (ja_JP)",
        "Русский (ru_RU)"
    ]

        // Form data: Section 2 (Location & Country Intelligence)
    property string selectedRegion: "Asia"
    property string selectedZone: "Kolkata"
    property string selectedLocale: "en_IN.UTF-8"
    property string selectedCountry: "India"
    property string selectedFlag: "🇮🇳"
    property string selectedCapital: "New Delhi"
    property string selectedTzName: "Asia/Kolkata (IST)"
    property string selectedUtcOffset: "+05:30"
    property real selectedOffsetHours: 5.5
    property string selectedCurrency: "₹ (INR)"
    property string selectedNumFormat: "1,23,456.78"
    property string selectedLatLon: "22.57° N, 88.36° E"
    property string selectedCityLocalTime: "10:55:00 AM"

    property var regionsList: ["Asia", "America", "Europe", "Africa", "Australia", "Pacific"]
    property var zonesMap: ({
        "Asia": ["Kolkata", "Tokyo", "Singapore", "Dubai", "Shanghai", "Seoul", "Bangkok", "Jakarta", "Riyadh"],
        "America": ["New York", "Los Angeles", "Chicago", "Toronto", "Vancouver", "Sao Paulo", "Buenos Aires", "Mexico City"],
        "Europe": ["London", "Berlin", "Paris", "Amsterdam", "Moscow", "Rome", "Zurich", "Madrid", "Stockholm"],
        "Africa": ["Cairo", "Johannesburg", "Nairobi", "Lagos", "Casablanca"],
        "Australia": ["Sydney", "Melbourne", "Perth", "Brisbane", "Adelaide"],
        "Pacific": ["Auckland", "Honolulu", "Fiji", "Guam"]
    })

    // Complete Country Dossier Dataset (inspired by worldmap.page)
    property var citiesGeoData: [
        {country: "India", flag: "🇮🇳", city: "Kolkata", capital: "New Delhi", region: "Asia", zone: "Kolkata", tz: "Asia/Kolkata (IST)", offset: "+05:30", hours: 5.5, locale: "en_IN.UTF-8", currency: "₹ (INR)", num: "1,23,456.78", normX: 0.7105, normY: 0.4274, lat: "22.57° N", lon: "88.36° E"},
        {country: "Japan", flag: "🇯🇵", city: "Tokyo", capital: "Tokyo", region: "Asia", zone: "Tokyo", tz: "Asia/Tokyo (JST)", offset: "+09:00", hours: 9.0, locale: "ja_JP.UTF-8", currency: "¥ (JPY)", num: "1,234,567", normX: 0.8632, normY: 0.3226, lat: "35.67° N", lon: "139.65° E"},
        {country: "China", flag: "🇨🇳", city: "Shanghai", capital: "Beijing", region: "Asia", zone: "Shanghai", tz: "Asia/Shanghai (CST)", offset: "+08:00", hours: 8.0, locale: "zh_CN.UTF-8", currency: "¥ (CNY)", num: "1,234,567.89", normX: 0.7895, normY: 0.3790, lat: "31.23° N", lon: "121.47° E"},
        {country: "Singapore", flag: "🇸🇬", city: "Singapore", capital: "Singapore", region: "Asia", zone: "Singapore", tz: "Asia/Singapore (SGT)", offset: "+08:00", hours: 8.0, locale: "en_SG.UTF-8", currency: "$ (SGD)", num: "1,234,567.89", normX: 0.7526, normY: 0.5565, lat: "1.35° N", lon: "103.82° E"},
        {country: "United Arab Emirates", flag: "🇦🇪", city: "Dubai", capital: "Abu Dhabi", region: "Asia", zone: "Dubai", tz: "Asia/Dubai (GST)", offset: "+04:00", hours: 4.0, locale: "ar_AE.UTF-8", currency: "AED", num: "1,234,567.89", normX: 0.6263, normY: 0.3952, lat: "25.20° N", lon: "55.27° E"},
        {country: "South Korea", flag: "🇰🇷", city: "Seoul", capital: "Seoul", region: "Asia", zone: "Seoul", tz: "Asia/Seoul (KST)", offset: "+09:00", hours: 9.0, locale: "ko_KR.UTF-8", currency: "₩ (KRW)", num: "1,234,567", normX: 0.8158, normY: 0.3306, lat: "37.56° N", lon: "126.97° E"},
        {country: "Thailand", flag: "🇹🇭", city: "Bangkok", capital: "Bangkok", region: "Asia", zone: "Bangkok", tz: "Asia/Bangkok (ICT)", offset: "+07:00", hours: 7.0, locale: "th_TH.UTF-8", currency: "฿ (THB)", num: "1,234,567.89", normX: 0.7421, normY: 0.4758, lat: "13.75° N", lon: "100.50° E"},
        {country: "Indonesia", flag: "🇮🇩", city: "Jakarta", capital: "Jakarta", region: "Asia", zone: "Jakarta", tz: "Asia/Jakarta (WIB)", offset: "+07:00", hours: 7.0, locale: "id_ID.UTF-8", currency: "Rp (IDR)", num: "1.234.567", normX: 0.7737, normY: 0.5968, lat: "6.20° S", lon: "106.84° E"},
        {country: "Saudi Arabia", flag: "🇸🇦", city: "Riyadh", capital: "Riyadh", region: "Asia", zone: "Riyadh", tz: "Asia/Riyadh (AST)", offset: "+03:00", hours: 3.0, locale: "ar_SA.UTF-8", currency: "SAR", num: "1,234,567.89", normX: 0.6000, normY: 0.4113, lat: "24.71° N", lon: "46.67° E"},
        {country: "United Kingdom", flag: "🇬🇧", city: "London", capital: "London", region: "Europe", zone: "London", tz: "Europe/London (GMT/BST)", offset: "+00:00", hours: 0.0, locale: "en_GB.UTF-8", currency: "£ (GBP)", num: "1,234,567.89", normX: 0.4684, normY: 0.2661, lat: "51.50° N", lon: "0.12° W"},
        {country: "France", flag: "🇫🇷", city: "Paris", capital: "Paris", region: "Europe", zone: "Paris", tz: "Europe/Paris (CET)", offset: "+01:00", hours: 1.0, locale: "fr_FR.UTF-8", currency: "€ (EUR)", num: "1 234 567,89", normX: 0.4789, normY: 0.3065, lat: "48.85° N", lon: "2.35° E"},
        {country: "Germany", flag: "🇩🇪", city: "Berlin", capital: "Berlin", region: "Europe", zone: "Berlin", tz: "Europe/Berlin (CET)", offset: "+01:00", hours: 1.0, locale: "de_DE.UTF-8", currency: "€ (EUR)", num: "1.234.567,89", normX: 0.5053, normY: 0.2823, lat: "52.52° N", lon: "13.40° E"},
        {country: "Netherlands", flag: "🇳🇱", city: "Amsterdam", capital: "Amsterdam", region: "Europe", zone: "Amsterdam", tz: "Europe/Amsterdam (CET)", offset: "+01:00", hours: 1.0, locale: "nl_NL.UTF-8", currency: "€ (EUR)", num: "1.234.567,89", normX: 0.4874, normY: 0.2742, lat: "52.36° N", lon: "4.90° E"},
        {country: "Italy", flag: "🇮🇹", city: "Rome", capital: "Rome", region: "Europe", zone: "Rome", tz: "Europe/Rome (CET)", offset: "+01:00", hours: 1.0, locale: "it_IT.UTF-8", currency: "€ (EUR)", num: "1.234.567,89", normX: 0.5000, normY: 0.3468, lat: "41.90° N", lon: "12.49° E"},
        {country: "Spain", flag: "🇪🇸", city: "Madrid", capital: "Madrid", region: "Europe", zone: "Madrid", tz: "Europe/Madrid (CET)", offset: "+01:00", hours: 1.0, locale: "es_ES.UTF-8", currency: "€ (EUR)", num: "1.234.567,89", normX: 0.4526, normY: 0.3548, lat: "40.41° N", lon: "3.70° W"},
        {country: "Switzerland", flag: "🇨🇭", city: "Zurich", capital: "Bern", region: "Europe", zone: "Zurich", tz: "Europe/Zurich (CET)", offset: "+01:00", hours: 1.0, locale: "de_CH.UTF-8", currency: "CHF", num: "1'234'567.89", normX: 0.4926, normY: 0.3145, lat: "47.37° N", lon: "8.54° E"},
        {country: "Russia", flag: "🇷🇺", city: "Moscow", capital: "Moscow", region: "Europe", zone: "Moscow", tz: "Europe/Moscow (MSK)", offset: "+03:00", hours: 3.0, locale: "ru_RU.UTF-8", currency: "₽ (RUB)", num: "1 234 567,89", normX: 0.5684, normY: 0.2258, lat: "55.75° N", lon: "37.61° E"},
        {country: "Sweden", flag: "🇸🇪", city: "Stockholm", capital: "Stockholm", region: "Europe", zone: "Stockholm", tz: "Europe/Stockholm (CET)", offset: "+01:00", hours: 1.0, locale: "sv_SE.UTF-8", currency: "kr (SEK)", num: "1 234 567,89", normX: 0.5211, normY: 0.2097, lat: "59.32° N", lon: "18.06° E"},
        {country: "United States", flag: "🇺🇸", city: "New York", capital: "Washington, D.C.", region: "America", zone: "New York", tz: "America/New_York (EST)", offset: "-05:00", hours: -5.0, locale: "en_US.UTF-8", currency: "$ (USD)", num: "1,234,567.89", normX: 0.2684, normY: 0.3145, lat: "40.71° N", lon: "74.00° W"},
        {country: "United States", flag: "🇺🇸", city: "Los Angeles", capital: "Washington, D.C.", region: "America", zone: "Los Angeles", tz: "America/Los_Angeles (PST)", offset: "-08:00", hours: -8.0, locale: "en_US.UTF-8", currency: "$ (USD)", num: "1,234,567.89", normX: 0.1737, normY: 0.3468, lat: "34.05° N", lon: "118.24° W"},
        {country: "United States", flag: "🇺🇸", city: "Chicago", capital: "Washington, D.C.", region: "America", zone: "Chicago", tz: "America/Chicago (CST)", offset: "-06:00", hours: -6.0, locale: "en_US.UTF-8", currency: "$ (USD)", num: "1,234,567.89", normX: 0.2316, normY: 0.3145, lat: "41.87° N", lon: "87.62° W"},
        {country: "Canada", flag: "🇨🇦", city: "Toronto", capital: "Ottawa", region: "America", zone: "Toronto", tz: "America/Toronto (EST)", offset: "-05:00", hours: -5.0, locale: "en_CA.UTF-8", currency: "$ (CAD)", num: "1,234,567.89", normX: 0.2579, normY: 0.2903, lat: "43.65° N", lon: "79.38° W"},
        {country: "Canada", flag: "🇨🇦", city: "Vancouver", capital: "Ottawa", region: "America", zone: "Vancouver", tz: "America/Vancouver (PST)", offset: "-08:00", hours: -8.0, locale: "en_CA.UTF-8", currency: "$ (CAD)", num: "1,234,567.89", normX: 0.1684, normY: 0.2581, lat: "49.28° N", lon: "123.12° W"},
        {country: "Brazil", flag: "🇧🇷", city: "Sao Paulo", capital: "Brasilia", region: "America", zone: "Sao Paulo", tz: "America/Sao_Paulo (BRT)", offset: "-03:00", hours: -3.0, locale: "pt_BR.UTF-8", currency: "R$ (BRL)", num: "1.234.567,89", normX: 0.3316, normY: 0.6613, lat: "23.55° S", lon: "46.63° W"},
        {country: "Argentina", flag: "🇦🇷", city: "Buenos Aires", capital: "Buenos Aires", region: "America", zone: "Buenos Aires", tz: "America/Argentina/Buenos_Aires (ART)", offset: "-03:00", hours: -3.0, locale: "es_AR.UTF-8", currency: "$ (ARS)", num: "1.234.567,89", normX: 0.3105, normY: 0.7339, lat: "34.60° S", lon: "58.38° W"},
        {country: "Mexico", flag: "🇲🇽", city: "Mexico City", capital: "Mexico City", region: "America", zone: "Mexico City", tz: "America/Mexico_City (CST)", offset: "-06:00", hours: -6.0, locale: "es_MX.UTF-8", currency: "$ (MXN)", num: "1,234,567.89", normX: 0.1947, normY: 0.4113, lat: "19.43° N", lon: "99.13° W"},
        {country: "Egypt", flag: "🇪🇬", city: "Cairo", capital: "Cairo", region: "Africa", zone: "Cairo", tz: "Africa/Cairo (EET)", offset: "+02:00", hours: 2.0, locale: "ar_EG.UTF-8", currency: "EGP", num: "1,234,567.89", normX: 0.5421, normY: 0.3871, lat: "30.04° N", lon: "31.23° E"},
        {country: "South Africa", flag: "🇿🇦", city: "Johannesburg", capital: "Pretoria", region: "Africa", zone: "Johannesburg", tz: "Africa/Johannesburg (SAST)", offset: "+02:00", hours: 2.0, locale: "en_ZA.UTF-8", currency: "R (ZAR)", num: "1 234 567,89", normX: 0.5421, normY: 0.7177, lat: "26.20° S", lon: "28.04° E"},
        {country: "Kenya", flag: "🇰🇪", city: "Nairobi", capital: "Nairobi", region: "Africa", zone: "Nairobi", tz: "Africa/Nairobi (EAT)", offset: "+03:00", hours: 3.0, locale: "en_KE.UTF-8", currency: "KSh", num: "1,234,567.89", normX: 0.5632, normY: 0.5403, lat: "1.29° S", lon: "36.82° E"},
        {country: "Nigeria", flag: "🇳🇬", city: "Lagos", capital: "Abuja", region: "Africa", zone: "Lagos", tz: "Africa/Lagos (WAT)", offset: "+01:00", hours: 1.0, locale: "en_NG.UTF-8", currency: "₦ (NGN)", num: "1,234,567.89", normX: 0.4789, normY: 0.5161, lat: "6.52° N", lon: "3.37° E"},
        {country: "Morocco", flag: "🇲🇦", city: "Casablanca", capital: "Rabat", region: "Africa", zone: "Casablanca", tz: "Africa/Casablanca (WET)", offset: "+01:00", hours: 1.0, locale: "ar_MA.UTF-8", currency: "MAD", num: "1 234 567,89", normX: 0.4421, normY: 0.3790, lat: "33.57° N", lon: "7.58° W"},
        {country: "Australia", flag: "🇦🇺", city: "Sydney", capital: "Canberra", region: "Australia", zone: "Sydney", tz: "Australia/Sydney (AEST)", offset: "+11:00", hours: 11.0, locale: "en_AU.UTF-8", currency: "$ (AUD)", num: "1,234,567.89", normX: 0.8842, normY: 0.7339, lat: "33.86° S", lon: "151.20° E"},
        {country: "Australia", flag: "🇦🇺", city: "Melbourne", capital: "Canberra", region: "Australia", zone: "Melbourne", tz: "Australia/Melbourne (AEST)", offset: "+11:00", hours: 11.0, locale: "en_AU.UTF-8", currency: "$ (AUD)", num: "1,234,567.89", normX: 0.8684, normY: 0.7581, lat: "37.81° S", lon: "144.96° E"},
        {country: "Australia", flag: "🇦🇺", city: "Perth", capital: "Canberra", region: "Australia", zone: "Perth", tz: "Australia/Perth (AWST)", offset: "+08:00", hours: 8.0, locale: "en_AU.UTF-8", currency: "$ (AUD)", num: "1,234,567.89", normX: 0.8000, normY: 0.7177, lat: "31.95° S", lon: "115.86° E"},
        {country: "Australia", flag: "🇦🇺", city: "Brisbane", capital: "Canberra", region: "Australia", zone: "Brisbane", tz: "Australia/Brisbane (AEST)", offset: "+10:00", hours: 10.0, locale: "en_AU.UTF-8", currency: "$ (AUD)", num: "1,234,567.89", normX: 0.8895, normY: 0.6935, lat: "27.47° S", lon: "153.02° E"},
        {country: "Australia", flag: "🇦🇺", city: "Adelaide", capital: "Canberra", region: "Australia", zone: "Adelaide", tz: "Australia/Adelaide (ACST)", offset: "+10:30", hours: 10.5, locale: "en_AU.UTF-8", currency: "$ (AUD)", num: "1,234,567.89", normX: 0.8579, normY: 0.7419, lat: "34.92° S", lon: "138.60° E"},
        {country: "New Zealand", flag: "🇳🇿", city: "Auckland", capital: "Wellington", region: "Pacific", zone: "Auckland", tz: "Pacific/Auckland (NZDT)", offset: "+13:00", hours: 13.0, locale: "en_NZ.UTF-8", currency: "$ (NZD)", num: "1,234,567.89", normX: 0.9579, normY: 0.7823, lat: "36.84° S", lon: "174.76° E"},
        {country: "United States", flag: "🇺🇸", city: "Honolulu", capital: "Washington, D.C.", region: "Pacific", zone: "Honolulu", tz: "Pacific/Honolulu (HST)", offset: "-10:00", hours: -10.0, locale: "en_US.UTF-8", currency: "$ (USD)", num: "1,234,567.89", normX: 0.0737, normY: 0.4032, lat: "21.30° N", lon: "157.85° W"},
        {country: "Fiji", flag: "🇫🇯", city: "Fiji", capital: "Suva", region: "Pacific", zone: "Fiji", tz: "Pacific/Fiji (FJT)", offset: "+12:00", hours: 12.0, locale: "en_FJ.UTF-8", currency: "FJ$", num: "1,234,567.89", normX: 0.9632, normY: 0.6129, lat: "18.14° S", lon: "178.44° E"},
        {country: "Guam", flag: "🇬🇺", city: "Guam", capital: "Hagåtña", region: "Pacific", zone: "Guam", tz: "Pacific/Guam (ChST)", offset: "+10:00", hours: 10.0, locale: "en_US.UTF-8", currency: "$ (USD)", num: "1,234,567.89", normX: 0.8947, normY: 0.4758, lat: "13.44° N", lon: "144.79° E"}
    ]

    property real markerNormX: 0.7105
    property real markerNormY: 0.4274
    property bool markerInitialized: true

    function selectCityByIndex(idx) {
        if (idx < 0 || idx >= root.citiesGeoData.length) return
        var c = root.citiesGeoData[idx]
        root.selectedRegion = c.region
        root.selectedZone = c.zone
        root.selectedLocale = c.locale
        root.selectedCountry = c.country
        root.selectedFlag = c.flag
        root.selectedCapital = c.capital
        root.selectedTzName = c.tz
        root.selectedUtcOffset = c.offset
        root.selectedOffsetHours = c.hours
        root.selectedCurrency = c.currency
        root.selectedNumFormat = c.num
        root.selectedLatLon = c.lat + ", " + c.lon
        root.markerNormX = c.normX
        root.markerNormY = c.normY
        root.markerInitialized = true
        root.updateCityClock()
        if (c.country === "Germany" || c.country === "Switzerland") root.setKeyboardLayout("German (QWERTZ)")
        else if (c.country === "France") root.setKeyboardLayout("French (AZERTY)")
        else if (c.country === "Spain") root.setKeyboardLayout("Spanish")
        else if (c.country === "Japan") root.setKeyboardLayout("Japanese (Kana)")
        else if (c.country === "United Kingdom") root.setKeyboardLayout("English (UK)")
    }

    function selectCityByName(cityName) {
        for (var i = 0; i < root.citiesGeoData.length; i++) {
            if (root.citiesGeoData[i].city === cityName || root.citiesGeoData[i].zone === cityName) {
                root.selectCityByIndex(i)
                return
            }
        }
    }

    function findNearestCity(clickNormX, clickNormY) {
        var best = -1, bestDist = 1e9
        for (var i = 0; i < root.citiesGeoData.length; i++) {
            var dx = root.citiesGeoData[i].normX - clickNormX
            var dy = root.citiesGeoData[i].normY - clickNormY
            var d = dx*dx + dy*dy
            if (d < bestDist) { bestDist = d; best = i }
        }
        return best
    }

    function updateCityClock() {
        var date = new Date()
        var utc = date.getTime() + (date.getTimezoneOffset() * 60000)
        var cityDate = new Date(utc + (3600000 * root.selectedOffsetHours))
        root.selectedCityLocalTime = Qt.formatTime(cityDate, "hh:mm:ss AP")
    }

    // Form data: Section 3 (Keyboard Dynamic Layout Models)
    property string selectedKeyModel: "Generic 105-Key PC (intl.)"
    property string selectedKeyLayout: "English (US)"
    property string selectedKeyVariant: "Default"
    property string keyTestText: "Umbrella Hive Terminal Security Protocol v1.0"
    property string lastPressedKey: ""

function setKeyboardLayout(layoutName) {
        root.selectedKeyLayout = layoutName
        var v = root.getVariantsForLayout(layoutName)
        root.selectedKeyVariant = v[0]
    }

    function getVariantsForLayout(layout) {
        if (layout === "English (US)") return ["Default", "altgr-intl (with dead keys)", "Dvorak", "Colemak", "Workman"]
        if (layout === "English (UK)") return ["Default", "Extended (AltGr)", "Dvorak", "Colemak"]
        if (layout === "German (QWERTZ)") return ["Default", "No Dead Keys", "Dvorak (German)", "Macintosh"]
        if (layout === "French (AZERTY)") return ["Default", "AFNOR (NF Z71-300)", "Alternative", "Bépo (Dvorak-fr)"]
        if (layout === "Spanish") return ["Default (Spain)", "Latin American", "No Dead Keys", "Dvorak (Spanish)"]
        if (layout === "Hindi (InScript)") return ["Default (InScript)", "Bolnagri (Phonetic)", "KaGaPa", "Remington"]
        if (layout === "Japanese (Kana)") return ["Default (Kana)", "OADG 109A (Romaji)", "Kana Lock", "Alphanumeric"]
        return ["Default"]
    }

    function getKbRow1(model) {
        var isApple = (model === "Apple Magic Keyboard")
        if (isApple) {
            return [
                {label: "esc", w: 38, isAccent: true},
                {label: "F1 🔅", w: 32}, {label: "F2 🔆", w: 32}, {label: "F3 🪟", w: 32}, {label: "F4 🔍", w: 32},
                {label: "F5 🎙️", w: 32}, {label: "F6 🌙", w: 32}, {label: "F7 ⏪", w: 32}, {label: "F8 ⏯️", w: 32},
                {label: "F9 ⏩", w: 32}, {label: "F10 🔇", w: 32}, {label: "F11 🔉", w: 32}, {label: "F12 🔊", w: 32},
                {label: "⏏", w: 32, special: true}
            ]
        }
        return [
            {label: "Esc", w: 38, isAccent: true},
            {label: "F1", w: 32}, {label: "F2", w: 32}, {label: "F3", w: 32}, {label: "F4", w: 32},
            {label: "F5", w: 32}, {label: "F6", w: 32}, {label: "F7", w: 32}, {label: "F8", w: 32},
            {label: "F9", w: 32}, {label: "F10", w: 32}, {label: "F11", w: 32}, {label: "F12", w: 32},
            {label: "PrtSc", w: 32, special: true}
        ]
    }

    function getKbRow2(layout, variant, model) {
        var bkspLabel = (model === "Apple Magic Keyboard") ? "delete" : "Bksp"
        var keys = []

        if (layout === "German (QWERTZ)") {
            if (variant.indexOf("Dvorak") !== -1) {
                keys = [{label:"^"}, {label:"1"}, {label:"2"}, {label:"3"}, {label:"4"}, {label:"5"}, {label:"6"}, {label:"7"}, {label:"8"}, {label:"9"}, {label:"0"}, {label:"["}, {label:"]"}]
            } else {
                keys = [{label:"^", sub:"°"}, {label:"1", sub:"!"}, {label:"2", sub:"\""}, {label:"3", sub:"§"}, {label:"4", sub:"$"}, {label:"5", sub:"%"}, {label:"6", sub:"&"}, {label:"7", sub:"/"}, {label:"8", sub:"("}, {label:"9", sub:")"}, {label:"0", sub:"="}, {label:"ß", sub:"?"}, {label:"´", sub:"`"}]
            }
        } else if (layout === "French (AZERTY)") {
            if (variant.indexOf("Bépo") !== -1) {
                keys = [{label:"$", sub:"#"}, {label:"\"", sub:"1"}, {label:"«", sub:"2"}, {label:"»", sub:"3"}, {label:"(", sub:"4"}, {label:")", sub:"5"}, {label:"@", sub:"6"}, {label:"+", sub:"7"}, {label:"-", sub:"8"}, {label:"/", sub:"9"}, {label:"*", sub:"0"}, {label:"=", sub:"°"}, {label:"%", sub:"`"}]
            } else {
                keys = [{label:"²"}, {label:"&", sub:"1"}, {label:"é", sub:"2"}, {label:"\"", sub:"3"}, {label:"'", sub:"4"}, {label:"(", sub:"5"}, {label:"-", sub:"6"}, {label:"è", sub:"7"}, {label:"_", sub:"8"}, {label:"ç", sub:"9"}, {label:"à", sub:"0"}, {label:")", sub:"°"}, {label:"=", sub:"+"}]
            }
        } else if (layout === "Spanish") {
            if (variant.indexOf("Latin") !== -1) {
                keys = [{label:"|", sub:"°"}, {label:"1", sub:"!"}, {label:"2", sub:"\""}, {label:"3", sub:"#"}, {label:"4", sub:"$"}, {label:"5", sub:"%"}, {label:"6", sub:"&"}, {label:"7", sub:"/"}, {label:"8", sub:"("}, {label:"9", sub:")"}, {label:"0", sub:"="}, {label:"'", sub:"?"}, {label:"¿", sub:"¡"}]
            } else if (variant.indexOf("Dvorak") !== -1) {
                keys = [{label:"º"}, {label:"1"}, {label:"2"}, {label:"3"}, {label:"4"}, {label:"5"}, {label:"6"}, {label:"7"}, {label:"8"}, {label:"9"}, {label:"0"}, {label:"["}, {label:"]"}]
            } else {
                keys = [{label:"º", sub:"ª"}, {label:"1", sub:"!"}, {label:"2", sub:"\""}, {label:"3", sub:"·"}, {label:"4", sub:"$"}, {label:"5", sub:"%"}, {label:"6", sub:"&"}, {label:"7", sub:"/"}, {label:"8", sub:"("}, {label:"9", sub:")"}, {label:"0", sub:"="}, {label:"'", sub:"?"}, {label:"¡", sub:"¿"}]
            }
        } else if (layout === "English (UK)") {
            if (variant.indexOf("Dvorak") !== -1) {
                keys = [{label:"`"}, {label:"1"}, {label:"2"}, {label:"3"}, {label:"4"}, {label:"5"}, {label:"6"}, {label:"7"}, {label:"8"}, {label:"9"}, {label:"0"}, {label:"["}, {label:"]"}]
            } else {
                keys = [{label:"`", sub:"¬"}, {label:"1", sub:"!"}, {label:"2", sub:"\""}, {label:"3", sub:"£"}, {label:"4", sub:"$"}, {label:"5", sub:"%"}, {label:"6", sub:"^"}, {label:"7", sub:"&"}, {label:"8", sub:"*"}, {label:"9", sub:"("}, {label:"0", sub:")"}, {label:"-", sub:"_"}, {label:"=", sub:"+"}]
            }
        } else if (layout === "Hindi (InScript)") {
            if (variant.indexOf("Bolnagri") !== -1 || variant.indexOf("KaGaPa") !== -1) {
                keys = [{label:"`"}, {label:"१"}, {label:"२"}, {label:"३"}, {label:"४"}, {label:"५"}, {label:"६"}, {label:"७"}, {label:"८"}, {label:"९"}, {label:"०"}, {label:"-"}, {label:"="}]
            } else {
                keys = [{label:"ृ"}, {label:"१"}, {label:"२"}, {label:"३"}, {label:"४"}, {label:"५"}, {label:"६"}, {label:"७"}, {label:"८"}, {label:"९"}, {label:"०"}, {label:"-"}, {label:"ृ"}]
            }
        } else if (layout === "Japanese (Kana)") {
            if (variant.indexOf("Romaji") !== -1 || variant.indexOf("Alphanumeric") !== -1) {
                keys = [{label:"半角"}, {label:"1"}, {label:"2"}, {label:"3"}, {label:"4"}, {label:"5"}, {label:"6"}, {label:"7"}, {label:"8"}, {label:"9"}, {label:"0"}, {label:"-"}, {label:"^"}]
            } else {
                keys = [{label:"半角"}, {label:"ぬ"}, {label:"ふ"}, {label:"あ"}, {label:"う"}, {label:"え"}, {label:"お"}, {label:"या"}, {label:"ゆ"}, {label:"よ"}, {label:"わ"}, {label:"ほ"}, {label:"へ"}]
            }
        } else {
            if (variant.indexOf("Dvorak") !== -1) {
                keys = [{label:"`"}, {label:"1"}, {label:"2"}, {label:"3"}, {label:"4"}, {label:"5"}, {label:"6"}, {label:"7"}, {label:"8"}, {label:"9"}, {label:"0"}, {label:"["}, {label:"]"}]
            } else if (variant.indexOf("altgr") !== -1) {
                keys = [{label:"`", sub:"~"}, {label:"1", sub:"¡"}, {label:"2", sub:"²"}, {label:"3", sub:"³"}, {label:"4", sub:"¤"}, {label:"5", sub:"€"}, {label:"6", sub:"¼"}, {label:"7", sub:"½"}, {label:"8", sub:"¾"}, {label:"9", sub:"‘"}, {label:"0", sub:"’"}, {label:"-", sub:"¥"}, {label:"=", sub:"×"}]
            } else {
                keys = [{label:"`", sub:"~"}, {label:"1", sub:"!"}, {label:"2", sub:"@"}, {label:"3", sub:"#"}, {label:"4", sub:"$"}, {label:"5", sub:"%"}, {label:"6", sub:"^"}, {label:"7", sub:"&"}, {label:"8", sub:"*"}, {label:"9", sub:"("}, {label:"0", sub:")"}, {label:"-", sub:"_"}, {label:"=", sub:"+"}]
            }
        }

        for (var i = 0; i < keys.length; i++) {
            keys[i].w = 32
        }
        keys.push({label: bkspLabel, w: 46, special: true})
        keys.push({label: "Del", w: 32, special: true})
        return keys
    }

    function getKbRow3(layout, variant, model) {
        var keys = [{label: "Tab", w: 46, special: true}]
        var row = []

        if (layout === "German (QWERTZ)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["'", ",", ".", "P", "Y", "F", "G", "C", "R", "L", "/", "@", "\\"]
            } else {
                row = ["Q", "W", "E", "R", "T", "Z", "U", "I", "O", "P", "Ü", "+", "#"]
            }
        } else if (layout === "French (AZERTY)") {
            if (variant.indexOf("Bépo") !== -1) {
                row = ["B", "É", "P", "O", "È", "^", "V", "D", "L", "J", "Z", "W", "\\"]
            } else {
                row = ["A", "Z", "E", "R", "T", "Y", "U", "I", "O", "P", "^", "$", "*"]
            }
        } else if (layout === "Spanish") {
            if (variant.indexOf("Latin") !== -1) {
                row = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "´", "+", "}"]
            } else if (variant.indexOf("Dvorak") !== -1) {
                row = ["'", ",", ".", "P", "Y", "F", "G", "C", "R", "L", "/", "=", "\\"]
            } else {
                row = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "`", "+", "ç"]
            }
        } else if (layout === "English (UK)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["'", ",", ".", "P", "Y", "F", "G", "C", "R", "L", "/", "=", "#"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["Q", "W", "F", "P", "G", "J", "L", "U", "Y", ";", "[", "]", "#"]
            } else {
                row = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[", "]", "#"]
            }
        } else if (layout === "Hindi (InScript)") {
            if (variant.indexOf("Bolnagri") !== -1 || variant.indexOf("KaGaPa") !== -1) {
                row = ["क", "व", "ए", "र", "ट", "य", "उ", "इ", "ओ", "प", "[", "]", "\\"]
            } else {
                row = ["ौ", "ै", "ा", "ी", "ू", "ब", "ह", "ग", "द", "ज", "ड", "़", "ॉ"]
            }
        } else if (layout === "Japanese (Kana)") {
            if (variant.indexOf("Romaji") !== -1 || variant.indexOf("Alphanumeric") !== -1) {
                row = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "@", "[", "\\"]
            } else {
                row = ["た", "て", "い", "す", "か", "ん", "な", "に", "ら", "せ", "゛", "゜", "む"]
            }
        } else {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["'", ",", ".", "P", "Y", "F", "G", "C", "R", "L", "/", "=", "\\"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["Q", "W", "F", "P", "G", "J", "L", "U", "Y", ";", "[", "]", "\\"]
            } else if (variant.indexOf("Workman") !== -1) {
                row = ["Q", "D", "R", "W", "B", "J", "F", "U", "P", ";", "[", "]", "\\"]
            } else {
                row = ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[", "]", "\\"]
            }
        }

        for (var i = 0; i < row.length; i++) {
            var item = {label: row[i], w: (i === row.length - 1 ? 34 : 32)}
            if (layout === "German (QWERTZ)" && row[i] === "E") item.sub = "€"
            if (layout === "English (US)" && variant.indexOf("altgr") !== -1 && row[i] === "E") item.sub = "€"
            keys.push(item)
        }
        keys.push({label: "PgUp", w: 32, special: true})
        return keys
    }

    function getKbRow4(layout, variant, model) {
        var enterLabel = (model === "Apple Magic Keyboard") ? "return" : "Enter"
        var capsLabel = (variant.indexOf("Colemak") !== -1) ? "Bksp" : "Caps"
        var keys = [{label: capsLabel, w: 52, special: true}]
        var row = []

        if (layout === "German (QWERTZ)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["U", "I", "A", "E", "O", "S", "N", "R", "T", "D", "Y"]
            } else {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ö", "Ä"]
            }
        } else if (layout === "French (AZERTY)") {
            if (variant.indexOf("Bépo") !== -1) {
                row = ["A", "U", "I", "E", ",", "C", "T", "S", "R", "N", "M"]
            } else {
                row = ["Q", "S", "D", "F", "G", "H", "J", "K", "L", "M", "ù"]
            }
        } else if (layout === "Spanish") {
            if (variant.indexOf("Latin") !== -1) {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ñ", "{"]
            } else if (variant.indexOf("Dvorak") !== -1) {
                row = ["A", "O", "E", "U", "I", "D", "H", "T", "N", "S", "-"]
            } else {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ñ", "´"]
            }
        } else if (layout === "English (UK)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["A", "O", "E", "U", "I", "D", "H", "T", "N", "S", "-"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["A", "R", "S", "T", "D", "H", "N", "E", "I", "O", "'"]
            } else {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", ";", "'"]
            }
        } else if (layout === "Hindi (InScript)") {
            if (variant.indexOf("Bolnagri") !== -1 || variant.indexOf("KaGaPa") !== -1) {
                row = ["आ", "स", "द", "फ", "ग", "ह", "ज", "क", "ल", ";", "'"]
            } else {
                row = ["ो", "े", "्", "ि", "ु", "प", "र", "क", "त", "च", "ट"]
            }
        } else if (layout === "Japanese (Kana)") {
            if (variant.indexOf("Romaji") !== -1 || variant.indexOf("Alphanumeric") !== -1) {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", ";", ":"]
            } else {
                row = ["ち", "と", "し", "は", "き", "く", "ま", "の", "り", "れ", "け"]
            }
        } else {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["A", "O", "E", "U", "I", "D", "H", "T", "N", "S", "-"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["A", "R", "S", "T", "D", "H", "N", "E", "I", "O", "'"]
            } else if (variant.indexOf("Workman") !== -1) {
                row = ["A", "S", "H", "T", "G", "Y", "N", "E", "O", "I", "'"]
            } else {
                row = ["A", "S", "D", "F", "G", "H", "J", "K", "L", ";", "'"]
            }
        }

        for (var i = 0; i < row.length; i++) {
            keys.push({label: row[i], w: 32})
        }
        keys.push({label: enterLabel, w: 60, special: true, isAccent: true})
        keys.push({label: "PgDn", w: 32, special: true})
        return keys
    }

    function getKbRow5(layout, variant, model) {
        var isIso = (model === "Generic 105-Key PC (intl.)")
        var keys = [{label: "Shift", w: isIso ? 40 : 64, special: true}]

        if (isIso) {
            var isoKey = "<"
            if (layout === "English (UK)") isoKey = "\\"
            else if (layout === "French (AZERTY)" && variant.indexOf("Bépo") !== -1) isoKey = "Ê"
            else if (layout === "Hindi (InScript)") isoKey = "ऽ"
            else if (layout === "Japanese (Kana)") isoKey = "ろ"
            keys.push({label: isoKey, w: 32})
        }

        var row = []
        if (layout === "German (QWERTZ)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = ["Ü", "Q", "B", "P", "K", "M", "W", "V", "Z", "X"]
            } else {
                row = ["Y", "X", "C", "V", "B", "N", "M", ",", ".", "-"]
            }
        } else if (layout === "French (AZERTY)") {
            if (variant.indexOf("Bépo") !== -1) {
                row = ["À", "Y", "X", ":", "K", "?", "Q", "G", "H", "F"]
            } else {
                row = ["W", "X", "C", "V", "B", "N", ",", ";", ":", "!"]
            }
        } else if (layout === "Spanish") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = [";", "Q", "J", "K", "X", "B", "M", "W", "V", "Z"]
            } else {
                row = ["Z", "X", "C", "V", "B", "N", "M", ",", ".", "-"]
            }
        } else if (layout === "English (UK)") {
            if (variant.indexOf("Dvorak") !== -1) {
                row = [";", "Q", "J", "K", "X", "B", "M", "W", "V", "Z"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["Z", "X", "C", "V", "B", "K", "M", ",", ".", "/"]
            } else {
                row = ["Z", "X", "C", "V", "B", "N", "M", ",", ".", "/"]
            }
        } else if (layout === "Hindi (InScript)") {
            if (variant.indexOf("Bolnagri") !== -1 || variant.indexOf("KaGaPa") !== -1) {
                row = ["ज़", "क्ष", "च", "भ", "ब", "न", "म", ",", ".", "/"]
            } else {
                row = ["ॆ", "ं", "म", "न", "व", "ल", "स", ",", ".", "य"]
            }
        } else if (layout === "Japanese (Kana)") {
            if (variant.indexOf("Romaji") !== -1 || variant.indexOf("Alphanumeric") !== -1) {
                row = ["Z", "X", "C", "V", "B", "N", "M", ",", ".", "/"]
            } else {
                row = ["つ", "さ", "そ", "ひ", "こ", "み", "も", "ね", "る", "め"]
            }
        } else {
            if (variant.indexOf("Dvorak") !== -1) {
                row = [";", "Q", "J", "K", "X", "B", "M", "W", "V", "Z"]
            } else if (variant.indexOf("Colemak") !== -1) {
                row = ["Z", "X", "C", "V", "B", "K", "M", ",", ".", "/"]
            } else if (variant.indexOf("Workman") !== -1) {
                row = ["Z", "X", "M", "C", "V", "K", "L", ",", ".", "/"]
            } else {
                row = ["Z", "X", "C", "V", "B", "N", "M", ",", ".", "/"]
            }
        }

        for (var i = 0; i < row.length; i++) {
            keys.push({label: row[i], w: 32})
        }
        keys.push({label: "Shift", w: isIso ? 46 : 56, special: true})
        keys.push({label: "↑", w: 32, special: true, isArrow: true})
        keys.push({label: "End", w: 32, special: true})
        return keys
    }

    function getKbRow6(model) {
        if (model === "Apple Magic Keyboard") {
            return [
                {label: "fn 🌐", w: 40, special: true, color: "#888888"},
                {label: "control ⌃", w: 42, special: true, color: "#ffffff"},
                {label: "option ⌥", w: 42, special: true, color: "#ffffff"},
                {label: "command ⌘", w: 48, special: true, color: "#ffffff"},
                {label: "SPACE", w: 180, isSpace: true, color: "#ffffff"},
                {label: "command ⌘", w: 48, special: true, color: "#ffffff"},
                {label: "option ⌥", w: 42, special: true, color: "#ffffff"},
                {label: "←", w: 32, special: true, isArrow: true},
                {label: "↓", w: 32, special: true, isArrow: true},
                {label: "→", w: 32, special: true, isArrow: true}
            ]
        } else if (model === "Lenovo ThinkPad Keyboard") {
            return [
                {label: "Fn", w: 36, special: true, color: "#00d4ff"},
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "Super", w: 36, special: true, color: "#cc0000"},
                {label: "Alt", w: 38, special: true, color: "#ffffff"},
                {label: "SPACE", w: 188, isSpace: true, color: "#ffffff"},
                {label: "AltGr", w: 38, special: true, color: "#ffffff"},
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "←", w: 32, special: true, isArrow: true},
                {label: "↓", w: 32, special: true, isArrow: true},
                {label: "→", w: 32, special: true, isArrow: true}
            ]
        } else if (model === "Generic 104-Key PC") {
            return [
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "Super", w: 36, special: true, color: "#cc0000"},
                {label: "Alt", w: 38, special: true, color: "#ffffff"},
                {label: "SPACE", w: 190, isSpace: true, color: "#ffffff"},
                {label: "Alt", w: 38, special: true, color: "#ffffff"},
                {label: "Menu", w: 34, special: true, color: "#ffffff"},
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "←", w: 32, special: true, isArrow: true},
                {label: "↓", w: 32, special: true, isArrow: true},
                {label: "→", w: 32, special: true, isArrow: true}
            ]
        } else {
            return [
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "Super", w: 36, special: true, color: "#cc0000"},
                {label: "Alt", w: 38, special: true, color: "#ffffff"},
                {label: "SPACE", w: 190, isSpace: true, color: "#ffffff"},
                {label: "AltGr", w: 38, special: true, color: "#ffffff"},
                {label: "Menu", w: 34, special: true, color: "#ffffff"},
                {label: "Ctrl", w: 40, special: true, color: "#ffffff"},
                {label: "←", w: 32, special: true, isArrow: true},
                {label: "↓", w: 32, special: true, isArrow: true},
                {label: "→", w: 32, special: true, isArrow: true}
            ]
        }
    }

    function handleVirtualKeyPress(k) {
        root.lastPressedKey = k
        if (k === "Bksp" || k === "delete" || k === "⌫") {
            if (keyboardTestField.text.length > 0) {
                keyboardTestField.text = keyboardTestField.text.slice(0, -1)
            }
        } else if (k === "SPACE") {
            keyboardTestField.text += " "
        } else if (k === "Enter" || k === "return") {
            keyboardTestField.text += "\n"
        } else if (k === "Tab") {
            keyboardTestField.text += "    "
        } else if (k === "TrackPoint") {
            keyboardTestField.text += "•"
        } else if (k === "←" || k === "Left") {
            if (keyboardTestField.cursorPosition > 0) {
                keyboardTestField.cursorPosition = keyboardTestField.cursorPosition - 1
            }
        } else if (k === "→" || k === "Right") {
            if (keyboardTestField.cursorPosition < keyboardTestField.text.length) {
                keyboardTestField.cursorPosition = keyboardTestField.cursorPosition + 1
            }
        } else if (k === "↑" || k === "Up") {
            keyboardTestField.cursorPosition = 0
        } else if (k === "↓" || k === "Down") {
            keyboardTestField.cursorPosition = keyboardTestField.text.length
        } else if (k === "Del") {
            if (keyboardTestField.cursorPosition < keyboardTestField.text.length) {
                var p = keyboardTestField.cursorPosition
                keyboardTestField.text = keyboardTestField.text.slice(0, p) + keyboardTestField.text.slice(p + 1)
                keyboardTestField.cursorPosition = p
            }
        } else if (k === "PgUp") {
            keyboardTestField.cursorPosition = 0
        } else if (k === "PgDn" || k === "End") {
            keyboardTestField.cursorPosition = keyboardTestField.text.length
        } else if (k.length === 1) {
            keyboardTestField.text += k
        }
    }

    property var kbRow1: getKbRow1(selectedKeyModel)
    property var kbRow2: getKbRow2(selectedKeyLayout, selectedKeyVariant, selectedKeyModel)
    property var kbRow3: getKbRow3(selectedKeyLayout, selectedKeyVariant, selectedKeyModel)
    property var kbRow4: getKbRow4(selectedKeyLayout, selectedKeyVariant, selectedKeyModel)
    property var kbRow5: getKbRow5(selectedKeyLayout, selectedKeyVariant, selectedKeyModel)
    property var kbRow6: getKbRow6(selectedKeyModel)

    // Form data: Section 4 (Partitions)
    property string selectedTargetDisk: "/dev/nvme0n1 — 512.1 GB Umbrella NVMe SSD (Samsung 990 Pro)"
    property string partitionOption: "erase" // "erase", "alongside", "manual"
    property string selectedFilesystem: "Btrfs (subvolumes: @, @home, @snapshots, zstd)"
    property string selectedSwapOption: "Swap to file (8 GB)"
    property bool encryptSystem: false
    property string selectedDiskDevice: selectedTargetDisk.indexOf(" — ") !== -1 ? selectedTargetDisk.split(" — ")[0] : "/dev/nvme0n1"
    property string selectedDiskSize: selectedTargetDisk.indexOf(" — ") !== -1 ? (selectedTargetDisk.split(" — ")[1].split(" ")[0] + " " + selectedTargetDisk.split(" — ")[1].split(" ")[1]) : "512.1 GB"

    // Form data: Section 5 (Users)
    property string userFullName: "Umbrella Operative"
    property string userName: "umbrella"
    property string hostName: "hive-workstation"
    property string userPassword: "admin"
    property string repeatPassword: "admin"
    property bool autoLogin: false
    property bool rootSamePassword: true
    property string rootPassword: ""
    property string repeatRootPassword: ""
    property bool showPasswordText: false

    // Form data: Section 7 (Install / Slideshow & Logs)
    property int currentSlideIndex: 0
    property int totalSlidesCount: 4
    property bool autoPlayEnabled: true
    property real installProgress: 0.18
    property bool showTerminalLog: false
    property var terminalLogs: [
        "[INFO] Calamares Installer initialization started.",
        "[INFO] Target disk: /dev/nvme0n1 selected.",
        "[INFO] Creating GPT partition table with parted...",
        "[INFO] Formatting EFI System Partition (/boot/efi) as FAT32...",
        "[INFO] Formatting Root partition (/) as Btrfs with zstd compression...",
        "[INFO] Creating subvolumes: @, @home, @var, @snapshots...",
        "[INFO] Mounting subvolumes to /tmp/calamares-root...",
        "[INFO] Unpacking system image: /run/archiso/bootmnt/arch/x86_64/airootfs.sfs...",
        "[INFO] Extracted 42,914 filesystem objects into target root.",
        "[INFO] Setting locale en_IN.UTF-8 and console keymap us...",
        "[INFO] Creating user 'umbrella' with supplementary groups: wheel, audio, video, storage...",
        "[INFO] Configuring /etc/sudoers for wheel elevation...",
        "[INFO] Applying Red Queen KDE Plasma 6 look-and-feel & KWin visual effects...",
        "[INFO] Building mkinitcpio initramfs with Plymouth hooks...",
        "[INFO] Installing GRUB UEFI bootloader to /boot/efi...",
        "[INFO] Enabling systemd units: sddm.service, NetworkManager.service, ollama.service..."
    ]

    // Form data: Section 8 (Finish)
    property bool restartNowChecked: true
    property string systemRebootMessage: ""

    // Live clock timer for Location & HUD
    property string currentClockString: "10:55:00 AM"
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var date = new Date()
            root.currentClockString = Qt.formatTime(date, "hh:mm:ss AP")
            root.updateCityClock()
        }
    }

    // Auto slideshow timer
    Timer {
        id: autoSlideTimer
        interval: 6000
        running: root.autoPlayEnabled && root.currentSectionIndex === 6
        repeat: true
        onTriggered: {
            root.currentSlideIndex = (root.currentSlideIndex + 1) % root.totalSlidesCount
        }
    }

    // Dynamic install progress timer
    Timer {
        id: progressTimer
        interval: 150
        running: root.currentSectionIndex === 6 && root.installProgress < 1.0
        repeat: true
        onTriggered: {
            if (root.installProgress < 1.0) {
                root.installProgress = Math.min(1.0, root.installProgress + 0.003)
                if (root.installProgress >= 1.0) {
                    root.installProgress = 1.0
                }
            }
        }
    }

    // ========================================================================
    // HELPER FUNCTIONS
    // ========================================================================
    function goToSection(index) {
        if (index >= 0 && index < root.totalSectionsCount) {
            root.currentSectionIndex = index
            if (index === 6 && root.installProgress < 0.1) {
                root.installProgress = 0.15
            }
        }
    }

    function nextSection() {
        if (root.currentSectionIndex < root.totalSectionsCount - 1) {
            goToSection(root.currentSectionIndex + 1)
        } else if (root.currentSectionIndex === 7) {
            // Finish clicked
            rebootModal.visible = true
        }
    }

    function prevSection() {
        if (root.currentSectionIndex > 0) {
            goToSection(root.currentSectionIndex - 1)
        }
    }

    function getInstallStepText() {
        if (root.installProgress < 0.15) return "Partitioning target drive (" + root.selectedDiskDevice + ")..."
        if (root.installProgress < 0.35) return "Creating Btrfs subvolumes (@, @home, @snapshots, @var)..."
        if (root.installProgress < 0.60) return "Unpacking system image (airootfs.sfs)..."
        if (root.installProgress < 0.75) return "Configuring Red Queen HUD, KDE Plasma 6 & Zsh shell..."
        if (root.installProgress < 0.88) return "Configuring Plymouth silent boot, SDDM & systemd services..."
        if (root.installProgress < 0.98) return "Installing GRUB UEFI bootloader to /boot/efi..."
        return "Installation finalized. Ready to reboot."
    }

    // ========================================================================
    // MAIN APP LAYOUT
    // ========================================================================
    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ====================================================================
        // LEFT CALAMARES SIDEBAR
        // ====================================================================
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 230
            color: "#080101"

            // Right border line
            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: "#2a0808"
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Umbrella Header Logo & Brand
                RowLayout {
                    spacing: 10
                    Image {
                        source: "../archiso/airootfs/usr/share/pixmaps/umbrella-logo.png"
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                    ColumnLayout {
                        spacing: 1
                        Text {
                            text: "UMBRELLA OS"
                            font.pixelSize: 13
                            font.bold: true
                            font.letterSpacing: 1.5
                            color: "#ffffff"
                        }
                        Text {
                            text: "SYSTEM INSTALLER"
                            font.pixelSize: 9
                            font.bold: true
                            color: "#cc0000"
                        }
                        Text {
                            text: "RED QUEEN v1.0"
                            font.pixelSize: 8
                            font.family: "Monospace"
                            color: "#883333"
                        }
                    }
                }

                // Separator
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#2a0808"
                }

                // 8 Installer Steps List
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 6

                    Repeater {
                        model: root.stepNames

                        Rectangle {
                            Layout.fillWidth: true
                            height: 36
                            radius: 4
                            color: index === root.currentSectionIndex ? "#240505" : (stepMouseArea.containsMouse ? "#140303" : "transparent")
                            border.color: index === root.currentSectionIndex ? "#cc0000" : (stepMouseArea.containsMouse ? "#441111" : "transparent")
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                // Status Indicator
                                Rectangle {
                                    width: 18
                                    height: 18
                                    radius: 9
                                    color: index === root.currentSectionIndex ? "#ff2222" : (index < root.currentSectionIndex ? "#00aa44" : "#1c0505")
                                    border.color: index === root.currentSectionIndex ? "#ff6666" : (index < root.currentSectionIndex ? "#00ff66" : "#441111")
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: index < root.currentSectionIndex ? "✓" : (index === root.currentSectionIndex ? "▶" : "" + (index + 1))
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: index === root.currentSectionIndex ? "#ffffff" : (index < root.currentSectionIndex ? "#ffffff" : "#666666")
                                    }
                                }

                                Text {
                                    text: modelData
                                    font.pixelSize: 12
                                    font.bold: index === root.currentSectionIndex
                                    color: index === root.currentSectionIndex ? "#ffffff" : (index < root.currentSectionIndex ? "#cccccc" : "#666666")
                                    Layout.fillWidth: true
                                }
                            }

                            MouseArea {
                                id: stepMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.goToSection(index)
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Security Protocol Footer Tag
                Rectangle {
                    Layout.fillWidth: true
                    height: 48
                    color: "#120303"
                    radius: 4
                    border.color: "#330808"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 2
                        Text {
                            text: "HIVE SECURITY PROTOCOL"
                            font.pixelSize: 8
                            font.bold: true
                            font.family: "Monospace"
                            color: "#ff3333"
                        }
                        Text {
                            text: "DIRECTIVE 4.0: OPERATIONAL\nARCH KERNEL: 6.x HARDENED"
                            font.pixelSize: 8
                            font.family: "Monospace"
                            color: "#885555"
                        }
                    }
                }
            }
        }

        // ====================================================================
        // RIGHT MAIN CONTENT AREA & NAVIGATION
        // ====================================================================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#0d0202"

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Top Glowing Accent Bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 3
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#00000000" }
                        GradientStop { position: 0.5; color: "#cc0000" }
                        GradientStop { position: 1.0; color: "#00000000" }
                    }
                }

                // Top Quick Jump Section Bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 34
                    color: "#0f0202"

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: "#240606"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 6

                        Text {
                            text: "SECTIONS:"
                            font.pixelSize: 10
                            font.bold: true
                            font.family: "Monospace"
                            color: "#662222"
                        }

                        Repeater {
                            model: root.stepNames
                            Rectangle {
                                height: 22
                                Layout.preferredWidth: pillText.contentWidth + 14
                                radius: 3
                                color: index === root.currentSectionIndex ? "#cc0000" : (pillMouse.containsMouse ? "#2a0808" : "#140303")
                                border.color: index === root.currentSectionIndex ? "#ff4444" : "#330808"
                                border.width: 1

                                Text {
                                    id: pillText
                                    anchors.centerIn: parent
                                    text: (index + 1) + ". " + modelData
                                    font.pixelSize: 10
                                    font.bold: index === root.currentSectionIndex
                                    color: index === root.currentSectionIndex ? "#ffffff" : "#888888"
                                }

                                MouseArea {
                                    id: pillMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.goToSection(index)
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: "CLOCK: " + root.currentClockString
                            font.pixelSize: 10
                            font.bold: true
                            font.family: "Monospace"
                            color: "#cc0000"
                        }
                    }
                }

                // ============================================================
                // CENTRAL DYNAMIC SECTION VIEW (STACK OF 8 SECTIONS)
                // ============================================================
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // --------------------------------------------------------
                    // SECTION 1: WELCOME
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 0
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 14

                            // Welcome Header Banner
                            RowLayout {
                                spacing: 16
                                Image {
                                    source: "../archiso/airootfs/usr/share/pixmaps/umbrella-logo.png"
                                    Layout.preferredWidth: 64
                                    Layout.preferredHeight: 64
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }
                                ColumnLayout {
                                    spacing: 4
                                    Text {
                                        text: "Welcome to Umbrella OS 1.0"
                                        font.pixelSize: 20
                                        font.bold: true
                                        color: "#ffffff"
                                    }
                                    Text {
                                        text: "Arch Linux base • KDE Plasma 6 (Wayland) • Red Queen Autonomous Suite"
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: "#cc0000"
                                    }
                                    Text {
                                        text: "This installer will guide you through setting up Umbrella OS on your workstation or laboratory node."
                                        font.pixelSize: 11
                                        color: "#a0a0a0"
                                    }
                                }
                            }

                            // Language Selector Card
                            Rectangle {
                                Layout.fillWidth: true
                                height: 74
                                radius: 6
                                color: "#140404"
                                border.color: "#441111"
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 6

                                    Text {
                                        text: "SELECT INSTALLATION & SYSTEM LANGUAGE:"
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "Monospace"
                                        color: "#cc3333"
                                    }

                                    ComboBox {
                                        id: langCombo
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        model: root.languageOptions
                                        currentIndex: root.languageOptions.indexOf(root.selectedLanguage)
                                        onActivated: {
                                            root.selectedLanguage = currentText
                                        }

                                        background: Rectangle {
                                            color: "#1f0606"
                                            radius: 4
                                            border.color: langCombo.hovered ? "#cc0000" : "#551111"
                                            border.width: 1
                                        }

                                        contentItem: Text {
                                            leftPadding: 10
                                            text: langCombo.displayText
                                            font.pixelSize: 12
                                            color: "#ffffff"
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                }
                            }

                            // System Diagnostic Requirements Checklist
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 6
                                color: "#120303"
                                border.color: "#330808"
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    spacing: 10

                                    Text {
                                        text: "HARDWARE PRE-REQUISITES & DIAGNOSTIC AUDIT:"
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "Monospace"
                                        color: "#888888"
                                    }

                                    // Checks Grid
                                    GridLayout {
                                        columns: 2
                                        Layout.fillWidth: true
                                        rowSpacing: 10
                                        columnSpacing: 16

                                        // Item 1: RAM
                                        RowLayout {
                                            spacing: 8
                                            Rectangle { width: 20; height: 20; radius: 10; color: "#008833"; Text { anchors.centerIn: parent; text: "✓"; color: "#fff"; font.bold: true } }
                                            ColumnLayout {
                                                spacing: 1
                                                Text { text: "Memory: >= 4.0 GB"; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                                Text { text: "16.0 GB DDR5 RAM detected (Optimal)"; font.pixelSize: 10; color: "#00cc66" }
                                            }
                                        }

                                        // Item 2: Storage
                                        RowLayout {
                                            spacing: 8
                                            Rectangle { width: 20; height: 20; radius: 10; color: "#008833"; Text { anchors.centerIn: parent; text: "✓"; color: "#fff"; font.bold: true } }
                                            ColumnLayout {
                                                spacing: 1
                                                Text { text: "Available Storage: >= 25.0 GB"; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                                Text { text: "512.1 GB NVMe SSD detected (Optimal)"; font.pixelSize: 10; color: "#00cc66" }
                                            }
                                        }

                                        // Item 3: Power
                                        RowLayout {
                                            spacing: 8
                                            Rectangle { width: 20; height: 20; radius: 10; color: "#008833"; Text { anchors.centerIn: parent; text: "✓"; color: "#fff"; font.bold: true } }
                                            ColumnLayout {
                                                spacing: 1
                                                Text { text: "Power Source: AC Power"; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                                Text { text: "Connected to continuous power grid"; font.pixelSize: 10; color: "#00cc66" }
                                            }
                                        }

                                        // Item 4: Network
                                        RowLayout {
                                            spacing: 8
                                            Rectangle { width: 20; height: 20; radius: 10; color: "#008833"; Text { anchors.centerIn: parent; text: "✓"; color: "#fff"; font.bold: true } }
                                            ColumnLayout {
                                                spacing: 1
                                                Text { text: "Network: Hive Uplink"; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                                Text { text: "Connected to Internet & Pacman mirrors"; font.pixelSize: 10; color: "#00cc66" }
                                            }
                                        }
                                    }

                                    Item { Layout.fillHeight: true }

                                    // Confidentiality Warning banner
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 38
                                        radius: 4
                                        color: "#200404"
                                        border.color: "#881111"
                                        border.width: 1

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 8
                                            Text {
                                                text: "⚠"
                                                font.pixelSize: 14
                                                color: "#ff3333"
                                            }
                                            Text {
                                                text: "NOTICE: Raccoon City Hive Terminal v1.0. All deployment activities are secured under Umbrella Security Directive 4.0."
                                                font.pixelSize: 10
                                                color: "#dd9999"
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 2: LOCATION
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 1
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 14

                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: "Location & Timezone Selection"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#ffffff"
                                }
                                Text {
                                    text: "Please select your region and city to automatically configure system clock, locale, and regional numeric formats."
                                    font.pixelSize: 11
                                    color: "#a0a0a0"
                                }
                            }

                                                        // High-Resolution Interactive Vector World Map (Political Boundaries)
                            Rectangle {
                                id: mapContainer
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 6
                                color: "#080101"
                                border.color: "#330808"
                                border.width: 1
                                clip: true

                                // SVG Political World Map Background (crisp vector with borders)
                                Image {
                                    id: worldMapSvg
                                    anchors.fill: parent
                                    source: "../assets/calamares/world-map-redqueen.svg"
                                    fillMode: Image.Stretch
                                    smooth: true
                                    mipmap: true
                                }

                                // Interactive Click & Hover MouseArea across entire world
                                MouseArea {
                                    id: mapMouseArea
                                    anchors.fill: parent
                                    cursorShape: Qt.CrossCursor
                                    hoverEnabled: true

                                    onClicked: function(mouse) {
                                        var nx = mouse.x / width
                                        var ny = mouse.y / height
                                        var idx = root.findNearestCity(nx, ny)
                                        if (idx >= 0) {
                                            root.selectCityByIndex(idx)
                                        }
                                    }
                                }

                                // City Hub Glowing Dots across all major world countries
                                Repeater {
                                    model: root.citiesGeoData

                                    Item {
                                        x: modelData.normX * mapContainer.width - 5
                                        y: modelData.normY * mapContainer.height - 5
                                        width: 10
                                        height: 10

                                        property bool isSelected: (modelData.zone === root.selectedZone)

                                        // Outer pulsing halo on selected
                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: isSelected ? 18 : 6
                                            height: isSelected ? 18 : 6
                                            radius: width / 2
                                            color: isSelected ? "#40ff0000" : "#1a880000"
                                            border.color: isSelected ? "#ff3333" : "#661111"
                                            border.width: 1
                                            Behavior on width { NumberAnimation { duration: 200 } }
                                            Behavior on height { NumberAnimation { duration: 200 } }
                                        }

                                        // Center core dot
                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: isSelected ? 6 : 3
                                            height: isSelected ? 3 : 3
                                            radius: width / 2
                                            color: isSelected ? "#ffffff" : "#cc3333"
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.selectCityByIndex(index)
                                        }
                                    }
                                }

                                // Animated Target Radar Reticle on Selected City
                                Item {
                                    id: targetReticle
                                    width: 80
                                    height: 80
                                    x: root.markerNormX * mapContainer.width - 40
                                    y: root.markerNormY * mapContainer.height - 40
                                    visible: root.markerInitialized

                                    Behavior on x { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                                    Behavior on y { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

                                    // Outer scanner ring
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 56; height: 56; radius: 28
                                        color: "transparent"
                                        border.color: "#ff2222"
                                        border.width: 1.5
                                        opacity: 0.7
                                    }

                                    // Inner targeting circle
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 24; height: 24; radius: 12
                                        color: "#22ff0000"
                                        border.color: "#ffffff"
                                        border.width: 1.5
                                    }

                                    // Center red dot
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 6; height: 6; radius: 3
                                        color: "#ff2222"
                                    }

                                    // Crosshairs
                                    Rectangle { anchors.centerIn: parent; width: 1; height: 64; color: "#aa2222" }
                                    Rectangle { anchors.centerIn: parent; width: 64; height: 1; color: "#aa2222" }
                                }

                                // COUNTRY DOSSIER CARD (Top-Left HUD - inspired by worldmap.page)
                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.margins: 12
                                    width: 320
                                    height: 100
                                    radius: 5
                                    color: "#180303"
                                    opacity: 0.94
                                    border.color: "#881a1a"
                                    border.width: 1

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        spacing: 3

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8
                                            Text {
                                                text: root.selectedFlag
                                                font.pixelSize: 22
                                            }
                                            ColumnLayout {
                                                spacing: 0
                                                Text {
                                                    text: root.selectedCountry.toUpperCase()
                                                    font.pixelSize: 13
                                                    font.bold: true
                                                    font.letterSpacing: 1
                                                    color: "#ffffff"
                                                }
                                                Text {
                                                    text: "Capital: " + root.selectedCapital + " • " + root.selectedZone
                                                    font.pixelSize: 9
                                                    font.family: "Monospace"
                                                    color: "#dd8888"
                                                }
                                            }
                                            Item { Layout.fillWidth: true }
                                            Rectangle {
                                                height: 18
                                                Layout.preferredWidth: tzBadgeText.contentWidth + 10
                                                radius: 3
                                                color: "#2b0606"
                                                border.color: "#cc0000"
                                                Text {
                                                    id: tzBadgeText
                                                    anchors.centerIn: parent
                                                    text: root.selectedUtcOffset
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    font.family: "Monospace"
                                                    color: "#00ff66"
                                                }
                                            }
                                        }

                                        Rectangle { Layout.fillWidth: true; height: 1; color: "#330808" }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Text {
                                                text: "LOCAL TIME: " + root.selectedCityLocalTime
                                                font.pixelSize: 10
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: "#00ff66"
                                            }
                                            Item { Layout.fillWidth: true }
                                            Text {
                                                text: root.selectedLatLon
                                                font.pixelSize: 9
                                                font.family: "Monospace"
                                                color: "#888888"
                                            }
                                        }

                                        Text {
                                            text: "Timezone: " + root.selectedTzName + " • " + root.selectedLocale
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#aaaaaa"
                                        }
                                    }
                                }

                                // LOCALE & FORMATS CARD (Bottom-Right HUD)
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 12
                                    width: 280
                                    height: 82
                                    radius: 5
                                    color: "#180303"
                                    opacity: 0.94
                                    border.color: "#881a1a"
                                    border.width: 1

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        spacing: 2

                                        RowLayout {
                                            Text { text: "LOCALE FORMATS PREVIEW"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#ff3333" }
                                            Item { Layout.fillWidth: true }
                                            Text { text: root.selectedLocale; font.pixelSize: 9; font.family: "Monospace"; color: "#00cc66" }
                                        }

                                        Text { text: "Numbers: " + root.selectedNumFormat + " • Currency: " + root.selectedCurrency; font.pixelSize: 10; color: "#cccccc" }
                                        Text { text: "Date: Friday, 23 October 2026"; font.pixelSize: 10; color: "#cccccc" }
                                        Text { text: "Active Zone: " + root.selectedRegion + " / " + root.selectedZone; font.pixelSize: 9; font.family: "Monospace"; color: "#888888" }
                                    }
                                }

                                // Top-Right HUD Tag: Click Instruction
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 12
                                    height: 22
                                    width: hintTxt.contentWidth + 14
                                    radius: 3
                                    color: "#200404"
                                    border.color: "#cc0000"
                                    border.width: 1

                                    Text {
                                        id: hintTxt
                                        anchors.centerIn: parent
                                        text: "CLICK ANY COUNTRY TO ACQUIRE TARGET"
                                        font.pixelSize: 9
                                        font.bold: true
                                        font.family: "Monospace"
                                        color: "#ff4444"
                                    }
                                }
                            }

                            // Region & Zone Dropdowns
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 14

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text {
                                        text: "REGION:"
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "Monospace"
                                        color: "#cc3333"
                                    }
                                    ComboBox {
                                        id: regionCombo
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 34
                                        model: root.regionsList
                                        currentIndex: root.regionsList.indexOf(root.selectedRegion)
                                        onActivated: {
                                            root.selectedRegion = currentText
                                            var zones = root.zonesMap[currentText]
                                            if (zones && zones.length > 0) {
                                                zoneCombo.model = zones
                                                root.selectedZone = zones[0]
                                                root.selectCityByName(zones[0])
                                            }
                                        }
                                        background: Rectangle {
                                            color: "#1a0404"
                                            radius: 4
                                            border.color: regionCombo.hovered ? "#cc0000" : "#441111"
                                            border.width: 1
                                        }
                                        contentItem: Text {
                                            leftPadding: 10
                                            text: regionCombo.displayText
                                            font.pixelSize: 12
                                            color: "#ffffff"
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text {
                                        text: "ZONE / CITY:"
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "Monospace"
                                        color: "#cc3333"
                                    }
                                    ComboBox {
                                        id: zoneCombo
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 34
                                        model: root.zonesMap[root.selectedRegion]
                                        currentIndex: model ? model.indexOf(root.selectedZone) : 0
                                        onActivated: {
                                            root.selectedZone = currentText
                                            root.selectCityByName(currentText)
                                        }
                                        background: Rectangle {
                                            color: "#1a0404"
                                            radius: 4
                                            border.color: zoneCombo.hovered ? "#cc0000" : "#441111"
                                            border.width: 1
                                        }
                                        contentItem: Text {
                                            leftPadding: 10
                                            text: zoneCombo.displayText
                                            font.pixelSize: 12
                                            color: "#ffffff"
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 3: KEYBOARD
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 2
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: "Keyboard Model & Layout"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#ffffff"
                                }
                                Text {
                                    text: "Select your hardware keyboard model and preferred key layout mapping."
                                    font.pixelSize: 11
                                    color: "#a0a0a0"
                                }
                            }

                            // Model & Layout Selectors Row
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 14

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            Text {
                                                text: "KEYBOARD MODEL:"
                                                font.pixelSize: 10
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: "#cc3333"
                                            }
                                            ComboBox {
                                                id: modelCombo
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 32
                                                model: ["Generic 105-Key PC (intl.)", "Generic 104-Key PC", "Lenovo ThinkPad Keyboard", "Apple Magic Keyboard"]
                                                currentIndex: Math.max(0, model.indexOf(root.selectedKeyModel))
                                                onActivated: root.selectedKeyModel = currentText
                                                background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111"; border.width: 1 }
                                                contentItem: Text { leftPadding: 10; text: modelCombo.displayText; color: "#fff"; verticalAlignment: Text.AlignVCenter }
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            Text {
                                                text: "KEYBOARD LAYOUT:"
                                                font.pixelSize: 10
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: "#cc3333"
                                            }
                                            ComboBox {
                                                id: layoutCombo
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 32
                                                model: ["English (US)", "English (UK)", "German (QWERTZ)", "French (AZERTY)", "Spanish", "Hindi (InScript)", "Japanese (Kana)"]
                                                currentIndex: Math.max(0, model.indexOf(root.selectedKeyLayout))
                                                onActivated: {
                                                    root.selectedKeyLayout = currentText
                                                    var v = root.getVariantsForLayout(currentText)
                                                    variantCombo.model = v
                                                    variantCombo.currentIndex = 0
                                                    root.selectedKeyVariant = v[0]
                                                }
                                                background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111"; border.width: 1 }
                                                contentItem: Text { leftPadding: 10; text: layoutCombo.displayText; color: "#fff"; verticalAlignment: Text.AlignVCenter }
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            Text {
                                                text: "VARIANT:"
                                                font.pixelSize: 10
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: "#cc3333"
                                            }
                                            ComboBox {
                                                id: variantCombo
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 32
                                                model: root.getVariantsForLayout(root.selectedKeyLayout)
                                                currentIndex: Math.max(0, model.indexOf(root.selectedKeyVariant))
                                                onActivated: root.selectedKeyVariant = currentText
                                                background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111"; border.width: 1 }
                                                contentItem: Text { leftPadding: 10; text: variantCombo.displayText; color: "#fff"; verticalAlignment: Text.AlignVCenter }
                                            }
                                        }
                                    }

                                    // Interactive Virtual Keyboard Diagram (Synchronized in Real Time)
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 236
                                        radius: 6
                                        color: "#100202"
                                        border.color: "#3a0808"
                                        border.width: 1

                                        ColumnLayout {
                                            anchors.centerIn: parent
                                            spacing: 4

                                            // Top HUD Status Badge
                                            RowLayout {
                                                Layout.alignment: Qt.AlignHCenter
                                                spacing: 8
                                                Rectangle {
                                                    width: 6
                                                    height: 6
                                                    radius: 3
                                                    color: "#00ff66"
                                                }
                                                Text {
                                                    text: "LIVE MATRIX SYNC:"
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    font.family: "Monospace"
                                                    color: "#ff3333"
                                                }
                                                Text {
                                                    text: root.selectedKeyModel + " • [" + root.selectedKeyLayout + " / " + root.selectedKeyVariant + "]"
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    font.family: "Monospace"
                                                    color: "#ffffff"
                                                }
                                                Rectangle {
                                                    visible: root.selectedKeyModel === "Lenovo ThinkPad Keyboard"
                                                    color: "#330505"
                                                    border.color: "#ff2222"
                                                    radius: 3
                                                    implicitWidth: tpText.implicitWidth + 10
                                                    implicitHeight: 16
                                                    Text {
                                                        id: tpText
                                                        anchors.centerIn: parent
                                                        text: "🔴 TrackPoint Nub Active"
                                                        font.pixelSize: 8
                                                        font.family: "Monospace"
                                                        color: "#ff8888"
                                                    }
                                                }
                                                Rectangle {
                                                    visible: root.selectedKeyModel === "Apple Magic Keyboard"
                                                    color: "#221111"
                                                    border.color: "#aa4444"
                                                    radius: 3
                                                    implicitWidth: macText.implicitWidth + 10
                                                    implicitHeight: 16
                                                    Text {
                                                        id: macText
                                                        anchors.centerIn: parent
                                                        text: " Mac Modifiers (⌘/⌥/⌃)"
                                                        font.pixelSize: 8
                                                        font.family: "Monospace"
                                                        color: "#ffffff"
                                                    }
                                                }
                                            }

                                            // Row 1: Esc + Function keys
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow1
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 23
                                                        radius: 3
                                                        property bool isPressed: root.lastPressedKey && root.lastPressedKey.toUpperCase() === modelData.label.toUpperCase()
                                                        color: isPressed ? "#ff2222" : (modelData.isAccent ? "#441212" : "#1a0505")
                                                        border.color: isPressed ? "#ff5555" : (modelData.isAccent ? "#cc3333" : "#441111")
                                                        border.width: 1
                                                        Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 8; color: modelData.isAccent ? "#ffaa33" : "#fff"; font.bold: !!modelData.isAccent }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.label)
                                                        }
                                                    }
                                                }
                                            }

                                            // Row 2: Number row
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow2
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 26
                                                        radius: 3
                                                        property bool isPressed: {
                                                            if (!root.lastPressedKey) return false
                                                            var lpk = root.lastPressedKey.toUpperCase()
                                                            if (lpk === modelData.label.toUpperCase()) return true
                                                            if (modelData.sub && root.lastPressedKey === modelData.sub) return true
                                                            return false
                                                        }
                                                        color: isPressed ? "#ff2222" : (modelData.special ? "#1a0404" : "#200606")
                                                        border.color: isPressed ? "#ff5555" : "#551111"
                                                        border.width: 1
                                                        Column {
                                                            anchors.centerIn: parent
                                                            spacing: 1
                                                            Text { visible: !!modelData.sub; anchors.horizontalCenter: parent.horizontalCenter; text: modelData.sub || ""; font.pixelSize: 7; color: "#ff8888" }
                                                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; font.pixelSize: modelData.label.length > 2 ? 8 : 10; font.bold: true; color: "#fff" }
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.label)
                                                        }
                                                    }
                                                }
                                            }

                                            // Row 3: Tab + QWERTY/AZERTY row
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow3
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 26
                                                        radius: 3
                                                        property bool isPressed: {
                                                            if (!root.lastPressedKey) return false
                                                            var lpk = root.lastPressedKey.toUpperCase()
                                                            if (lpk === modelData.label.toUpperCase()) return true
                                                            if (modelData.sub && root.lastPressedKey === modelData.sub) return true
                                                            return false
                                                        }
                                                        color: isPressed ? "#ff2222" : (modelData.special ? "#1a0404" : "#200606")
                                                        border.color: isPressed ? "#ff5555" : "#551111"
                                                        border.width: 1
                                                        Column {
                                                            anchors.centerIn: parent
                                                            spacing: 1
                                                            Text { visible: !!modelData.sub; anchors.horizontalCenter: parent.horizontalCenter; text: modelData.sub || ""; font.pixelSize: 7; color: "#ff8888" }
                                                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.label; font.pixelSize: modelData.label.length > 2 ? 8 : 10; font.bold: true; color: "#fff" }
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.label)
                                                        }
                                                    }
                                                }
                                            }

                                            // Row 4: Caps + Home row
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow4
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 26
                                                        radius: 3
                                                        property bool isPressed: root.lastPressedKey && root.lastPressedKey.toUpperCase() === modelData.label.toUpperCase()
                                                        color: isPressed ? "#ff2222" : (modelData.isAccent ? "#441212" : (modelData.special ? "#1a0404" : "#200606"))
                                                        border.color: isPressed ? "#ff5555" : (modelData.isAccent ? "#cc3333" : "#551111")
                                                        border.width: 1
                                                        Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: modelData.label.length > 2 ? 8 : 10; font.bold: true; color: modelData.isAccent ? "#ffaa33" : "#fff" }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.label)
                                                        }

                                                        // ThinkPad TrackPoint Nub between G & H
                                                        Rectangle {
                                                            visible: root.selectedKeyModel === "Lenovo ThinkPad Keyboard" && modelData.label === "G"
                                                            width: 10
                                                            height: 10
                                                            radius: 5
                                                            color: "#ff1111"
                                                            border.color: "#ffffff"
                                                            border.width: 1
                                                            z: 25
                                                            anchors.verticalCenter: parent.bottom
                                                            anchors.right: parent.right
                                                            anchors.rightMargin: -7
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.PointingHandCursor
                                                                onClicked: root.handleVirtualKeyPress("TrackPoint")
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            // Row 5: Shift + Lower row + Up Arrow
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow5
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 26
                                                        radius: 3
                                                        property bool isPressed: root.lastPressedKey && root.lastPressedKey.toUpperCase() === modelData.label.toUpperCase()
                                                        color: isPressed ? "#ff2222" : (modelData.isArrow ? "#441212" : (modelData.special ? "#1a0404" : "#200606"))
                                                        border.color: isPressed ? "#ff5555" : (modelData.isArrow ? "#cc3333" : "#551111")
                                                        border.width: 1
                                                        Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: modelData.isArrow ? 13 : (modelData.label.length > 2 ? 8 : 10); font.bold: true; color: modelData.isArrow ? "#ffaa33" : "#fff" }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.label)
                                                        }
                                                    }
                                                }
                                            }

                                            // Row 6: Bottom row + Left/Down/Right Arrows
                                            Row {
                                                spacing: 4
                                                Repeater {
                                                    model: root.kbRow6
                                                    Rectangle {
                                                        width: modelData.w
                                                        height: 25
                                                        radius: 3
                                                        property bool isPressed: modelData.isSpace ? (root.lastPressedKey === " " || root.lastPressedKey.toUpperCase() === "SPACE") : (root.lastPressedKey && root.lastPressedKey.toUpperCase() === modelData.label.toUpperCase())
                                                        color: isPressed ? "#ff2222" : (modelData.isArrow ? "#441212" : (modelData.isSpace ? "#220505" : "#1a0404"))
                                                        border.color: isPressed ? "#ff5555" : (modelData.isArrow ? "#cc3333" : (modelData.isSpace ? "#661111" : "#441111"))
                                                        border.width: 1
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.label
                                                            font.pixelSize: modelData.isArrow ? 13 : (modelData.isSpace ? 9 : 8)
                                                            font.bold: true
                                                            color: modelData.isArrow ? "#ffaa33" : (modelData.color ? modelData.color : (modelData.isSpace ? "#666666" : "#aaaaaa"))
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: root.handleVirtualKeyPress(modelData.isSpace ? " " : modelData.label)
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // Interactive Keyboard Test Box
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 72
                                        radius: 6
                                        color: "#140404"
                                        border.color: "#551111"
                                        border.width: 1

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 4

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Text {
                                                    text: "TYPE HERE TO TEST YOUR KEYBOARD:"
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    font.family: "Monospace"
                                                    color: "#cc3333"
                                                }
                                                Item { Layout.fillWidth: true }
                                                Text {
                                                    text: "LAST KEY: " + (root.lastPressedKey ? root.lastPressedKey : "NONE")
                                                    font.pixelSize: 9
                                                    font.family: "Monospace"
                                                    color: "#00cc66"
                                                }
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                spacing: 8

                                                TextField {
                                                    id: keyboardTestField
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 32
                                                    text: root.keyTestText
                                                    placeholderText: "Type any sentence, numbers or special characters to verify layout..."
                                                    color: "#ffffff"
                                                    font.pixelSize: 12
                                                    font.family: "Monospace"
                                                    selectByMouse: true
                                                    onTextChanged: {
                                                        root.keyTestText = text
                                                        if (text.length > 0) {
                                                            root.lastPressedKey = text[text.length - 1]
                                                        }
                                                    }
                                                    Keys.onPressed: function(event) {
                                                        if (event.key === Qt.Key_Left) root.lastPressedKey = "←"
                                                        else if (event.key === Qt.Key_Right) root.lastPressedKey = "→"
                                                        else if (event.key === Qt.Key_Up) root.lastPressedKey = "↑"
                                                        else if (event.key === Qt.Key_Down) root.lastPressedKey = "↓"
                                                        else if (event.key === Qt.Key_Delete) root.lastPressedKey = "Del"
                                                        else if (event.key === Qt.Key_PageUp) root.lastPressedKey = "PgUp"
                                                        else if (event.key === Qt.Key_PageDown) root.lastPressedKey = "PgDn"
                                                        else if (event.key === Qt.Key_End) root.lastPressedKey = "End"
                                                        else if (event.key === Qt.Key_Print) root.lastPressedKey = "PrtSc"
                                                        else if (event.key === Qt.Key_Backspace) root.lastPressedKey = (root.selectedKeyModel === "Apple Magic Keyboard") ? "delete" : "Bksp"
                                                        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.lastPressedKey = (root.selectedKeyModel === "Apple Magic Keyboard") ? "return" : "Enter"
                                                        else if (event.key === Qt.Key_Tab) root.lastPressedKey = "Tab"
                                                        else if (event.key === Qt.Key_Space) root.lastPressedKey = "SPACE"
                                                        else if (event.text) root.lastPressedKey = event.text
                                                    }

                                                    background: Rectangle {
                                                        color: "#200606"
                                                        radius: 4
                                                        border.color: keyboardTestField.activeFocus ? "#cc0000" : "#441111"
                                                        border.width: 1
                                                    }
                                                }

                                                Rectangle {
                                                    width: 60
                                                    height: 32
                                                    radius: 4
                                                    color: "#2a0808"
                                                    border.color: "#661111"
                                                    border.width: 1

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "Clear"
                                                        font.pixelSize: 11
                                                        color: "#dddddd"
                                                    }

                                                    MouseArea {
                                                        anchors.fill: parent
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: keyboardTestField.text = ""
                                                    }
                                                }
                                            }
                                        }
                                    }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 4: PARTITIONS
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 3
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: "Storage & Disk Partitioning"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#ffffff"
                                }
                                Text {
                                    text: "Choose the target drive and partitioning scheme for installing Umbrella OS."
                                    font.pixelSize: 11
                                    color: "#a0a0a0"
                                }
                            }

                            // Storage Device Selector
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Text {
                                    text: "STORAGE DISK:"
                                    font.pixelSize: 10
                                    font.bold: true
                                    font.family: "Monospace"
                                    color: "#cc3333"
                                }

                                ComboBox {
                                    id: diskCombo
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 32
                                    model: [
                                        "/dev/nvme0n1 — 512.1 GB Umbrella NVMe SSD (Samsung 990 Pro)",
                                        "/dev/sda — 1000.2 GB Secondary Hive Data Drive (Crucial MX500)"
                                    ]
                                    currentIndex: 0
                                    onActivated: root.selectedTargetDisk = currentText
                                    background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111"; border.width: 1 }
                                    contentItem: Text { leftPadding: 10; text: diskCombo.displayText; color: "#fff"; verticalAlignment: Text.AlignVCenter }
                                }
                            }

                            // 3 Partitioning Mode Cards
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                // Option 1: Erase Disk
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 120
                                    radius: 6
                                    color: root.partitionOption === "erase" ? "#260606" : "#120303"
                                    border.color: root.partitionOption === "erase" ? "#cc0000" : "#330808"
                                    border.width: 1.5

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 6

                                        RowLayout {
                                            spacing: 8
                                            Rectangle {
                                                width: 16; height: 16; radius: 8
                                                color: root.partitionOption === "erase" ? "#ff2222" : "transparent"
                                                border.color: "#cc0000"; border.width: 1.5
                                            }
                                            Text {
                                                text: "Erase Disk (Recommended)"
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: "#ffffff"
                                            }
                                        }

                                        Text {
                                            text: "Deletes all data on the selected disk and creates clean GPT partitions for Umbrella OS."
                                            font.pixelSize: 10
                                            color: "#aaaaaa"
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: "• Automatic EFI (512MB) + Btrfs Subvolumes"
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#00cc66"
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.partitionOption = "erase"
                                    }
                                }

                                // Option 2: Install Alongside
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 120
                                    radius: 6
                                    color: root.partitionOption === "alongside" ? "#260606" : "#120303"
                                    border.color: root.partitionOption === "alongside" ? "#cc0000" : "#330808"
                                    border.width: 1.5

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 6

                                        RowLayout {
                                            spacing: 8
                                            Rectangle {
                                                width: 16; height: 16; radius: 8
                                                color: root.partitionOption === "alongside" ? "#ff2222" : "transparent"
                                                border.color: "#cc0000"; border.width: 1.5
                                            }
                                            Text {
                                                text: "Install Alongside (Dual-Boot)"
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: "#ffffff"
                                            }
                                        }

                                        Text {
                                            text: "Shrinks an existing OS partition to make space for Umbrella OS without deleting existing files."
                                            font.pixelSize: 10
                                            color: "#aaaaaa"
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: "• Preserves Windows / other Linux OS"
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#888888"
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.partitionOption = "alongside"
                                    }
                                }

                                // Option 3: Manual Partitioning
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 120
                                    radius: 6
                                    color: root.partitionOption === "manual" ? "#260606" : "#120303"
                                    border.color: root.partitionOption === "manual" ? "#cc0000" : "#330808"
                                    border.width: 1.5

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 6

                                        RowLayout {
                                            spacing: 8
                                            Rectangle {
                                                width: 16; height: 16; radius: 8
                                                color: root.partitionOption === "manual" ? "#ff2222" : "transparent"
                                                border.color: "#cc0000"; border.width: 1.5
                                            }
                                            Text {
                                                text: "Manual Partitioning"
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: "#ffffff"
                                            }
                                        }

                                        Text {
                                            text: "Expert mode: manually create, delete, resize, and assign custom mount points."
                                            font.pixelSize: 10
                                            color: "#aaaaaa"
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: "• Full control over mount points"
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#888888"
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.partitionOption = "manual"
                                    }
                                }
                            }

                            // Visual Partition Diagram (Proposed Disk Layout)
                            Rectangle {
                                Layout.fillWidth: true
                                height: root.partitionOption === "manual" ? 134 : 104
                                radius: 6
                                color: "#140404"
                                border.color: "#441111"
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: root.partitionOption === "erase"
                                                  ? ("PROPOSED PARTITION LAYOUT (CLEAN INSTALL): " + root.selectedDiskDevice)
                                                  : (root.partitionOption === "alongside"
                                                     ? ("PROPOSED DUAL-BOOT PARTITION LAYOUT: " + root.selectedDiskDevice)
                                                     : ("MANUAL PARTITION TABLE & MOUNT POINTS: " + root.selectedDiskDevice))
                                            font.pixelSize: 9
                                            font.bold: true
                                            font.family: "Monospace"
                                            color: "#cc3333"
                                        }
                                        Item { Layout.fillWidth: true }
                                        Text {
                                            text: "Total: " + root.selectedDiskSize + " (GPT Partition Table)"
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#888888"
                                        }
                                    }

                                    // Graphical Multi-Partition Bar (Erase Disk Mode)
                                    RowLayout {
                                        visible: root.partitionOption === "erase"
                                        Layout.fillWidth: true
                                        height: 36
                                        spacing: 3

                                        // Partition 1: EFI ESP
                                        Rectangle {
                                            Layout.preferredWidth: 60
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#880000"
                                            border.color: "#cc2222"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "ESP /boot/efi"; font.pixelSize: 8; font.bold: true; color: "#fff" }
                                                Text { text: "512 MB (FAT32)"; font.pixelSize: 7; color: "#ddd" }
                                            }
                                        }

                                        // Partition 2: Btrfs Root
                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#cc1111"
                                            border.color: "#ff4444"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "Umbrella Root (/) • Btrfs Subvolumes (@, @home, @snapshots, @cache, @log)"; font.pixelSize: 10; font.bold: true; color: "#fff" }
                                                Text { text: "503.5 GB • zstd compression enabled • automated snapshots"; font.pixelSize: 8; color: "#ffe0e0" }
                                            }
                                        }

                                        // Partition 3: Swap
                                        Rectangle {
                                            Layout.preferredWidth: 80
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#441111"
                                            border.color: "#882222"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "Swap File"; font.pixelSize: 8; font.bold: true; color: "#fff" }
                                                Text { text: "8.0 GB"; font.pixelSize: 7; color: "#ddd" }
                                            }
                                        }
                                    }

                                    // Graphical Multi-Partition Bar (Alongside / Dual-Boot Mode)
                                    RowLayout {
                                        visible: root.partitionOption === "alongside"
                                        Layout.fillWidth: true
                                        height: 36
                                        spacing: 3

                                        // Partition 1: Existing Operating System (Preserved)
                                        Rectangle {
                                            Layout.preferredWidth: 260
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#101d2d"
                                            border.color: "#1e5387"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "🛡️ Existing OS (Windows / Linux)"; font.pixelSize: 9; font.bold: true; color: "#66aaff" }
                                                Text { text: "250.0 GB (NTFS/ext4) • Kept Intact"; font.pixelSize: 7; color: "#aaccff" }
                                            }
                                        }

                                        // Partition 2: EFI ESP
                                        Rectangle {
                                            Layout.preferredWidth: 55
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#880000"
                                            border.color: "#cc2222"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "ESP"; font.pixelSize: 8; font.bold: true; color: "#fff" }
                                                Text { text: "512 MB"; font.pixelSize: 7; color: "#ddd" }
                                            }
                                        }

                                        // Partition 3: Umbrella OS (Shrunk Free Space)
                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#cc1111"
                                            border.color: "#ff4444"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "Umbrella OS (/) • Btrfs (@, @home, @snapshots)"; font.pixelSize: 9; font.bold: true; color: "#fff" }
                                                Text { text: "253.5 GB • Allocated Free Space"; font.pixelSize: 7; color: "#ffe0e0" }
                                            }
                                        }

                                        // Partition 4: Swap
                                        Rectangle {
                                            Layout.preferredWidth: 70
                                            Layout.fillHeight: true
                                            radius: 3
                                            color: "#441111"
                                            border.color: "#882222"
                                            border.width: 1

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: 1
                                                Text { text: "Swap"; font.pixelSize: 8; font.bold: true; color: "#fff" }
                                                Text { text: "8.0 GB"; font.pixelSize: 7; color: "#ddd" }
                                            }
                                        }
                                    }

                                    // Manual Partition Table View (Expert Mode)
                                    ColumnLayout {
                                        visible: root.partitionOption === "manual"
                                        Layout.fillWidth: true
                                        spacing: 2

                                        // Table Header
                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8
                                            Text { text: "PARTITION"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#888888"; Layout.preferredWidth: 90 }
                                            Text { text: "FS TYPE"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#888888"; Layout.preferredWidth: 70 }
                                            Text { text: "MOUNT POINT"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#888888"; Layout.fillWidth: true }
                                            Text { text: "SIZE"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#888888"; Layout.preferredWidth: 60 }
                                            Text { text: "FLAGS"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#888888"; Layout.preferredWidth: 70 }
                                        }

                                        // Row 1: ESP
                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 18
                                            color: "#220505"
                                            radius: 2
                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 4
                                                anchors.rightMargin: 4
                                                spacing: 8
                                                Text { text: root.selectedDiskDevice + "p1"; font.pixelSize: 8; font.family: "Monospace"; color: "#ff8888"; Layout.preferredWidth: 90 }
                                                Text { text: "fat32"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffffff"; Layout.preferredWidth: 70 }
                                                Text { text: "/boot/efi"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#00ff66"; Layout.fillWidth: true }
                                                Text { text: "512 MB"; font.pixelSize: 8; font.family: "Monospace"; color: "#dddddd"; Layout.preferredWidth: 60 }
                                                Text { text: "boot, esp"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffaa00"; Layout.preferredWidth: 70 }
                                            }
                                        }

                                        // Row 2: Root Btrfs
                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 18
                                            color: "#280707"
                                            radius: 2
                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 4
                                                anchors.rightMargin: 4
                                                spacing: 8
                                                Text { text: root.selectedDiskDevice + "p2"; font.pixelSize: 8; font.family: "Monospace"; color: "#ff8888"; Layout.preferredWidth: 90 }
                                                Text { text: "btrfs"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffffff"; Layout.preferredWidth: 70 }
                                                Text { text: "/ (@, @home, @snapshots, @cache, @log)"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#00ff66"; Layout.fillWidth: true }
                                                Text { text: "503.5 GB"; font.pixelSize: 8; font.family: "Monospace"; color: "#dddddd"; Layout.preferredWidth: 60 }
                                                Text { text: "root"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffaa00"; Layout.preferredWidth: 70 }
                                            }
                                        }

                                        // Row 3: Swap
                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 18
                                            color: "#220505"
                                            radius: 2
                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 4
                                                anchors.rightMargin: 4
                                                spacing: 8
                                                Text { text: root.selectedDiskDevice + "p3"; font.pixelSize: 8; font.family: "Monospace"; color: "#ff8888"; Layout.preferredWidth: 90 }
                                                Text { text: "linux-swap"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffffff"; Layout.preferredWidth: 70 }
                                                Text { text: "[swap]"; font.pixelSize: 8; font.bold: true; font.family: "Monospace"; color: "#00ff66"; Layout.fillWidth: true }
                                                Text { text: "8.0 GB"; font.pixelSize: 8; font.family: "Monospace"; color: "#dddddd"; Layout.preferredWidth: 60 }
                                                Text { text: "swap"; font.pixelSize: 8; font.family: "Monospace"; color: "#ffaa00"; Layout.preferredWidth: 70 }
                                            }
                                        }
                                    }

                                    // Sub-options row
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 16

                                        Text {
                                            text: root.partitionOption === "alongside"
                                                  ? "Dual-Boot: Existing OS safe & untouched • GRUB OS-Prober enabled"
                                                  : (root.partitionOption === "manual"
                                                     ? "Manual Mode: Custom mount points • /boot/efi (FAT32) & / (Btrfs) required"
                                                     : "Filesystem: Btrfs (zstd:3) • Bootloader: GRUB UEFI • Subvolumes: @, @home, @snapshots")
                                            font.pixelSize: 9
                                            font.family: "Monospace"
                                            color: "#00cc66"
                                        }
                                        Item { Layout.fillWidth: true }
                                        Text { text: "TRIM: Enabled"; font.pixelSize: 9; font.family: "Monospace"; color: "#888888" }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 5: USERS
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 4
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: "User Identity & Security Credentials"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#ffffff"
                                }
                                Text {
                                    text: "Configure the primary operator account and administrative privileges for this Hive terminal."
                                    font.pixelSize: 11
                                    color: "#a0a0a0"
                                }
                            }

                            // 2-Column Form
                            GridLayout {
                                columns: 2
                                Layout.fillWidth: true
                                rowSpacing: 8
                                columnSpacing: 16

                                // Full Name
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: "WHAT IS YOUR NAME?"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                    TextField {
                                        id: fullNameInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: root.userFullName
                                        color: "#ffffff"
                                        onTextChanged: {
                                            root.userFullName = text
                                            if (text.length > 0) {
                                                root.userName = text.split(" ")[0].toLowerCase().replace(/[^a-z0-9]/g, "")
                                            }
                                        }
                                        background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111" }
                                    }
                                }

                                // Login Username
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: "LOGIN USERNAME (lowercase, sudo):"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                    TextField {
                                        id: userNameInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: root.userName
                                        color: "#ffffff"
                                        font.family: "Monospace"
                                        onTextChanged: root.userName = text
                                        background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111" }
                                    }
                                }

                                // Hostname
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: "NAME OF THIS COMPUTER (HOSTNAME):"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                    TextField {
                                        id: hostNameInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: root.hostName
                                        color: "#ffffff"
                                        font.family: "Monospace"
                                        onTextChanged: root.hostName = text
                                        background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111" }
                                    }
                                }

                                // Password Strength badge
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: "SECURITY CLEARANCE LEVEL:"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 32
                                        radius: 4
                                        color: "#180404"
                                        border.color: "#441111"
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            Text {
                                                text: root.userPassword.length >= 8 ? "LEVEL 4: UMBRELLA CIPHER SECURE" : (root.userPassword.length >= 4 ? "LEVEL 2: STANDARD ACCESS" : "LEVEL 1: WEAK CIPHER")
                                                font.pixelSize: 10
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: root.userPassword.length >= 8 ? "#00ff66" : (root.userPassword.length >= 4 ? "#ffaa00" : "#ff3333")
                                            }
                                        }
                                    }
                                }

                                // User Password
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: "CHOOSE A PASSWORD:"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                    TextField {
                                        id: passInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: root.userPassword
                                        echoMode: root.showPasswordText ? TextInput.Normal : TextInput.Password
                                        color: "#ffffff"
                                        onTextChanged: root.userPassword = text
                                        background: Rectangle { color: "#180404"; radius: 4; border.color: "#441111" }
                                    }
                                }

                                // Repeat Password
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    RowLayout {
                                        Text { text: "REPEAT PASSWORD:"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#cc3333" }
                                        Item { Layout.fillWidth: true }
                                        Text {
                                            text: root.userPassword === root.repeatPassword ? "✓ Passwords match" : "✗ Passwords do not match"
                                            font.pixelSize: 9
                                            font.bold: true
                                            color: root.userPassword === root.repeatPassword ? "#00ff66" : "#ff3333"
                                        }
                                    }
                                    TextField {
                                        id: repeatPassInput
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: root.repeatPassword
                                        echoMode: root.showPasswordText ? TextInput.Normal : TextInput.Password
                                        color: "#ffffff"
                                        onTextChanged: root.repeatPassword = text
                                        background: Rectangle { color: "#180404"; radius: 4; border.color: root.userPassword === root.repeatPassword ? "#008833" : "#cc0000" }
                                    }
                                }
                            }

                            // Toggles & Checkboxes
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Layout.topMargin: 6

                                // Toggle Show/Hide Passwords
                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 16; height: 16; radius: 3; color: root.showPasswordText ? "#cc0000" : "#1a0404"
                                        border.color: "#661111"; Text { anchors.centerIn: parent; text: root.showPasswordText ? "✓" : ""; color: "#fff"; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; onClicked: root.showPasswordText = !root.showPasswordText }
                                    }
                                    Text { text: "Show passwords as clear text"; font.pixelSize: 11; color: "#cccccc" }
                                }

                                // Toggle Autologin
                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 16; height: 16; radius: 3; color: root.autoLogin ? "#cc0000" : "#1a0404"
                                        border.color: "#661111"; Text { anchors.centerIn: parent; text: root.autoLogin ? "✓" : ""; color: "#fff"; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; onClicked: root.autoLogin = !root.autoLogin }
                                    }
                                    Text { text: "Log in automatically without asking for password on boot"; font.pixelSize: 11; color: "#cccccc" }
                                }

                                // Toggle Root password same
                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 16; height: 16; radius: 3; color: root.rootSamePassword ? "#cc0000" : "#1a0404"
                                        border.color: "#661111"; Text { anchors.centerIn: parent; text: root.rootSamePassword ? "✓" : ""; color: "#fff"; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; onClicked: root.rootSamePassword = !root.rootSamePassword }
                                    }
                                    Text { text: "Use the same password for the administrator account (root / sudo)"; font.pixelSize: 11; color: "#cccccc" }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 6: SUMMARY
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 5
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: "Review Installation Summary"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: "#ffffff"
                                }
                                Text {
                                    text: "All deployment choices have been aggregated. Please review before writing changes to disk."
                                    font.pixelSize: 11
                                    color: "#a0a0a0"
                                }
                            }

                            // 4 Review Summary Cards Grid
                            GridLayout {
                                columns: 2
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                rowSpacing: 10
                                columnSpacing: 12

                                // Card 1: Location
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 6
                                    color: "#140404"
                                    border.color: "#441111"
                                    border.width: 1
                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        Text { text: "1. LOCATION & LOCALE"; font.pixelSize: 10; font.bold: true; font.family: "Monospace"; color: "#cc0000" }
                                        Text { text: "• Country: " + root.selectedFlag + " " + root.selectedCountry + " (" + root.selectedCapital + ")"; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                        Text { text: "• Zone: " + root.selectedRegion + " / " + root.selectedZone + " (" + root.selectedUtcOffset + ")"; font.pixelSize: 11; color: "#ffffff" }
                                        Text { text: "• System Locale: " + root.selectedLocale + " • " + root.selectedCurrency; font.pixelSize: 10; color: "#aaaaaa" }
                                        Text { text: "• Language: " + root.selectedLanguage; font.pixelSize: 10; color: "#aaaaaa" }
                                    }
                                }

                                // Card 2: Keyboard
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 6
                                    color: "#140404"
                                    border.color: "#441111"
                                    border.width: 1
                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        Text { text: "2. KEYBOARD MAPPING"; font.pixelSize: 10; font.bold: true; font.family: "Monospace"; color: "#cc0000" }
                                        Text { text: "• Model: " + root.selectedKeyModel; font.pixelSize: 11; color: "#ffffff" }
                                        Text { text: "• Layout: " + root.selectedKeyLayout; font.pixelSize: 11; color: "#ffffff" }
                                        Text { text: "• Variant: " + root.selectedKeyVariant; font.pixelSize: 11; color: "#aaaaaa" }
                                    }
                                }

                                // Card 3: Partitions
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 6
                                    color: "#140404"
                                    border.color: "#441111"
                                    border.width: 1
                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        Text { text: "3. STORAGE & PARTITIONS"; font.pixelSize: 10; font.bold: true; font.family: "Monospace"; color: "#cc0000" }
                                        Text { text: "• Target: " + root.selectedDiskDevice + " (" + root.selectedDiskSize + ")"; font.pixelSize: 11; color: "#ffffff" }
                                        Text {
                                            text: "• Mode: " + (root.partitionOption === "erase" ? "Erase Disk (Clean Install)" : (root.partitionOption === "alongside" ? "Install Alongside (Dual-Boot)" : "Manual Custom Partitioning"))
                                            font.pixelSize: 11
                                            color: "#ffffff"
                                        }
                                        Text {
                                            text: root.partitionOption === "alongside" ? "• Existing OS: Preserved untouched (shrink & share)" : "• ESP: 512 MB FAT32 (/boot/efi)"
                                            font.pixelSize: 10
                                            color: "#aaaaaa"
                                        }
                                        Text {
                                            text: root.partitionOption === "manual" ? "• Custom Mounts: /boot/efi (512M), / (btrfs), [swap] (8G)" : "• Root: Btrfs Subvolumes (@, @home, @snapshots, @cache, @log)"
                                            font.pixelSize: 10
                                            color: "#aaaaaa"
                                        }
                                    }
                                }

                                // Card 4: Users
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 6
                                    color: "#140404"
                                    border.color: "#441111"
                                    border.width: 1
                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        Text { text: "4. USER & PERMISSIONS"; font.pixelSize: 10; font.bold: true; font.family: "Monospace"; color: "#cc0000" }
                                        Text { text: "• Real Name: " + root.userFullName; font.pixelSize: 11; color: "#ffffff" }
                                        Text { text: "• Username: " + root.userName; font.pixelSize: 11; color: "#ffffff" }
                                        Text { text: "• Hostname: " + root.hostName; font.pixelSize: 11; color: "#aaaaaa" }
                                        Text { text: "• Autologin: " + (root.autoLogin ? "Enabled" : "Disabled"); font.pixelSize: 10; color: "#aaaaaa" }
                                    }
                                }
                            }

                            // Prominent Warning Box
                            Rectangle {
                                Layout.fillWidth: true
                                height: 50
                                radius: 4
                                color: "#240404"
                                border.color: "#aa0000"
                                border.width: 1.5

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 12
                                    Text { text: "☣"; font.pixelSize: 22; color: "#ff2222" }
                                    ColumnLayout {
                                        spacing: 2
                                        Text { text: "WARNING: Calamares is about to modify your partition tables."; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                        Text { text: "Clicking 'Install Now' below will format /dev/nvme0n1 and begin writing system files."; font.pixelSize: 10; color: "#ff9999" }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 7: INSTALL (Slideshow, Progress & Logs)
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 6

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            // Central Slide Presentation Area
                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true

                                // SLIDE 1: Welcome & Red Queen
                                Item {
                                    anchors.fill: parent
                                    opacity: root.currentSlideIndex === 0 ? 1.0 : 0.0
                                    Behavior on opacity { NumberAnimation { duration: 400 } }
                                    visible: opacity > 0

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 14
                                        width: Math.min(parent.width - 60, 600)

                                        Image {
                                            source: "../archiso/airootfs/usr/share/pixmaps/umbrella-logo.png"
                                            Layout.preferredWidth: 84
                                            Layout.preferredHeight: 84
                                            Layout.alignment: Qt.AlignHCenter
                                            fillMode: Image.PreserveAspectFit
                                            smooth: true
                                        }

                                        Text {
                                            text: "UMBRELLA CORPORATION OS"
                                            font.pixelSize: 20
                                            font.bold: true
                                            font.letterSpacing: 2
                                            color: "#ffffff"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "RED QUEEN AI & SECURITY ARCHITECTURE"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#cc0000"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Umbrella OS is a high-performance Arch-based workstation engineered for autonomous systems development, security research, and local machine learning inference."
                                            font.pixelSize: 12
                                            color: "#a0a0a0"
                                            wrapMode: Text.WordWrap
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                // SLIDE 2: Developer & Local AI Stack
                                Item {
                                    anchors.fill: parent
                                    opacity: root.currentSlideIndex === 1 ? 1.0 : 0.0
                                    Behavior on opacity { NumberAnimation { duration: 400 } }
                                    visible: opacity > 0

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 14
                                        width: Math.min(parent.width - 60, 600)

                                        Rectangle {
                                            Layout.preferredWidth: 70
                                            Layout.preferredHeight: 70
                                            Layout.alignment: Qt.AlignHCenter
                                            radius: 35
                                            color: "#180303"
                                            border.color: "#cc0000"
                                            border.width: 1.5

                                            Text {
                                                anchors.centerIn: parent
                                                text: "AI"
                                                font.pixelSize: 28
                                                font.bold: true
                                                color: "#ff2222"
                                            }
                                        }

                                        Text {
                                            text: "LOCAL AI & MACHINE LEARNING READY"
                                            font.pixelSize: 18
                                            font.bold: true
                                            color: "#ffffff"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "OLLAMA • PYTORCH • NUMPY • FASTAPI • PYTHON 3"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#cc0000"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Preloaded with Ollama for zero-leak local LLM inference, PyTorch ML acceleration, Docker Compose containerization, and modern cyber security toolchains."
                                            font.pixelSize: 12
                                            color: "#a0a0a0"
                                            wrapMode: Text.WordWrap
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                // SLIDE 3: KDE Plasma 6 Desktop
                                Item {
                                    anchors.fill: parent
                                    opacity: root.currentSlideIndex === 2 ? 1.0 : 0.0
                                    Behavior on opacity { NumberAnimation { duration: 400 } }
                                    visible: opacity > 0

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 14
                                        width: Math.min(parent.width - 60, 600)

                                        Rectangle {
                                            Layout.preferredWidth: 70
                                            Layout.preferredHeight: 70
                                            Layout.alignment: Qt.AlignHCenter
                                            radius: 12
                                            color: "#180303"
                                            border.color: "#cc0000"
                                            border.width: 1.5

                                            Text {
                                                anchors.centerIn: parent
                                                text: "6"
                                                font.pixelSize: 32
                                                font.bold: true
                                                color: "#ffffff"
                                            }
                                        }

                                        Text {
                                            text: "KDE PLASMA 6 DESKTOP ENVIRONMENT"
                                            font.pixelSize: 18
                                            font.bold: true
                                            color: "#ffffff"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "RED QUEEN 60-30-10 CHROMATIC ACCENTS & SILENT BOOT"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#cc0000"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Synchronized dark desktop experience with KWin Gaussian blur, Wayland acceleration, custom Plymouth boot animations, and the Red Queen HUD terminal."
                                            font.pixelSize: 12
                                            color: "#a0a0a0"
                                            wrapMode: Text.WordWrap
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                // SLIDE 4: Disk Installation & NVMe
                                Item {
                                    anchors.fill: parent
                                    opacity: root.currentSlideIndex === 3 ? 1.0 : 0.0
                                    Behavior on opacity { NumberAnimation { duration: 400 } }
                                    visible: opacity > 0

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 14
                                        width: Math.min(parent.width - 60, 600)

                                        Rectangle {
                                            Layout.preferredWidth: 70
                                            Layout.preferredHeight: 70
                                            Layout.alignment: Qt.AlignHCenter
                                            radius: 12
                                            color: "#180303"
                                            border.color: "#cc0000"
                                            border.width: 1.5

                                            Text {
                                                anchors.centerIn: parent
                                                text: "SSD"
                                                font.pixelSize: 22
                                                font.bold: true
                                                font.family: "Monospace"
                                                color: "#00cc66"
                                            }
                                        }

                                        Text {
                                            text: "INSTALLING TO STORAGE DRIVE"
                                            font.pixelSize: 18
                                            font.bold: true
                                            color: "#ffffff"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "OPTIMIZED NVME / SSD STORAGE • GRUB UEFI • BTRFS"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: "#cc0000"
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Calamares is deploying the complete system directly to /dev/nvme0n1 with continuous TRIM support, modern PipeWire audio, and secure user sandboxing."
                                            font.pixelSize: 12
                                            color: "#a0a0a0"
                                            wrapMode: Text.WordWrap
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                // Collapsible Terminal Logs Drawer (Overlay)
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    height: root.showTerminalLog ? 160 : 0
                                    Behavior on height { NumberAnimation { duration: 250 } }
                                    color: "#050101"
                                    opacity: 0.95
                                    border.color: "#cc0000"
                                    border.width: 1
                                    clip: true

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        spacing: 4

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Text { text: "TERMINAL CONSOLE OUTPUT (PACMAN / MKINITCPIO / CALAMARES):"; font.pixelSize: 9; font.bold: true; font.family: "Monospace"; color: "#ff3333" }
                                            Item { Layout.fillWidth: true }
                                            Rectangle {
                                                width: hideLogsText.contentWidth + 12
                                                height: 20
                                                radius: 3
                                                color: "#2a0505"
                                                border.color: "#661111"
                                                Text {
                                                    id: hideLogsText
                                                    anchors.centerIn: parent
                                                    text: "HIDE LOGS [X]"
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                    font.family: "Monospace"
                                                    color: "#dddddd"
                                                }
                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: root.showTerminalLog = false
                                                }
                                            }
                                        }

                                        ListView {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            model: root.terminalLogs
                                            delegate: Text {
                                                text: modelData
                                                font.pixelSize: 9
                                                font.family: "Monospace"
                                                color: "#00cc66"
                                            }
                                        }
                                    }
                                }
                            }

                            // Bottom Installation Progress Bar & Slide Controls
                            Rectangle {
                                Layout.fillWidth: true
                                height: 96
                                color: "#090101"

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    height: 1
                                    color: "#2a0808"
                                }

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: root.getInstallStepText()
                                            font.pixelSize: 11
                                            font.family: "Monospace"
                                            color: "#cccccc"
                                        }
                                        Item { Layout.fillWidth: true }
                                        Text {
                                            text: Math.floor(root.installProgress * 100) + "%"
                                            font.pixelSize: 12
                                            font.bold: true
                                            font.family: "Monospace"
                                            color: "#ff2222"
                                        }
                                    }

                                    // Progress Bar
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 6
                                        radius: 3
                                        color: "#1a0404"

                                        Rectangle {
                                            width: parent.width * root.installProgress
                                            height: parent.height
                                            radius: 3
                                            gradient: Gradient {
                                                orientation: Gradient.Horizontal
                                                GradientStop { position: 0.0; color: "#880000" }
                                                GradientStop { position: 1.0; color: "#ff1111" }
                                            }
                                        }
                                    }

                                    // Slide Navigation & Simulator Controls Row
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 10

                                        // Slide dots
                                        Row {
                                            spacing: 5
                                            Repeater {
                                                model: root.totalSlidesCount
                                                Rectangle {
                                                    width: index === root.currentSlideIndex ? 20 : 6
                                                    height: 6
                                                    radius: 3
                                                    color: index === root.currentSlideIndex ? "#cc0000" : "#333333"
                                                    Behavior on width { NumberAnimation { duration: 200 } }
                                                    MouseArea {
                                                        anchors.fill: parent
                                                        onClicked: { root.currentSlideIndex = index; autoSlideTimer.restart() }
                                                    }
                                                }
                                            }
                                        }

                                        // Prev / Next Slides
                                        Rectangle {
                                            width: 60; height: 24; radius: 3; color: "#160303"; border.color: "#551111"
                                            Text { anchors.centerIn: parent; text: "◀ Prev"; font.pixelSize: 10; color: "#ddd" }
                                            MouseArea { anchors.fill: parent; onClicked: { root.currentSlideIndex = (root.currentSlideIndex - 1 + root.totalSlidesCount) % root.totalSlidesCount; autoSlideTimer.restart() } }
                                        }
                                        Rectangle {
                                            width: 60; height: 24; radius: 3; color: "#160303"; border.color: "#551111"
                                            Text { anchors.centerIn: parent; text: "Next ▶"; font.pixelSize: 10; color: "#ddd" }
                                            MouseArea { anchors.fill: parent; onClicked: { root.currentSlideIndex = (root.currentSlideIndex + 1) % root.totalSlidesCount; autoSlideTimer.restart() } }
                                        }

                                        // AutoPlay toggle
                                        Rectangle {
                                            width: 72; height: 24; radius: 3
                                            color: root.autoPlayEnabled ? "#220505" : "#160303"
                                            border.color: root.autoPlayEnabled ? "#cc0000" : "#551111"
                                            Text { anchors.centerIn: parent; text: root.autoPlayEnabled ? "⏸ Pause" : "▶ Play"; font.pixelSize: 10; color: "#ddd" }
                                            MouseArea { anchors.fill: parent; onClicked: root.autoPlayEnabled = !root.autoPlayEnabled }
                                        }

                                        Item { Layout.fillWidth: true }

                                        // Toggle Terminal Log button
                                        Rectangle {
                                            width: 105; height: 24; radius: 3; color: "#1a0505"; border.color: "#cc0000"
                                            Text { anchors.centerIn: parent; text: root.showTerminalLog ? "▼ Hide Logs" : "▲ Show Logs"; font.pixelSize: 10; font.bold: true; color: "#ff4444" }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showTerminalLog = !root.showTerminalLog }
                                        }

                                        // Fast Forward (100%) Simulation button
                                        Rectangle {
                                            width: 130; height: 24; radius: 3; color: "#250808"; border.color: "#ff3333"
                                            Text { anchors.centerIn: parent; text: "⏩ Complete (100%)"; font.pixelSize: 10; font.bold: true; color: "#ffffff" }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    root.installProgress = 1.0
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // --------------------------------------------------------
                    // SECTION 8: FINISH
                    // --------------------------------------------------------
                    Item {
                        anchors.fill: parent
                        visible: root.currentSectionIndex === 7
                        anchors.margins: 24

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 18
                            width: Math.min(parent.width - 60, 600)

                            // Glowing Umbrella Emblem
                            Item {
                                Layout.preferredWidth: 96
                                Layout.preferredHeight: 96
                                Layout.alignment: Qt.AlignHCenter

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 96
                                    height: 96
                                    radius: 48
                                    color: "#160303"
                                    border.color: "#00cc66"
                                    border.width: 2

                                    Image {
                                        anchors.centerIn: parent
                                        source: "../archiso/airootfs/usr/share/pixmaps/umbrella-logo.png"
                                        width: 72
                                        height: 72
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                    }
                                }
                            }

                            Text {
                                text: "Installation Complete"
                                font.pixelSize: 22
                                font.bold: true
                                color: "#ffffff"
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Text {
                                text: "UMBRELLA OS HAS BEEN SUCCESSFULLY INSTALLED"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#00cc66"
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Text {
                                text: "The Red Queen Hive Operating System has been successfully deployed to /dev/nvme0n1. You may now restart into your newly installed system, or continue exploring the live ISO environment."
                                font.pixelSize: 12
                                color: "#bbbbbb"
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                                Layout.fillWidth: true
                            }

                            // Telemetry Badges
                            Rectangle {
                                Layout.fillWidth: true
                                height: 60
                                radius: 6
                                color: "#140404"
                                border.color: "#330808"
                                border.width: 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 16

                                    ColumnLayout {
                                        spacing: 1
                                        Text { text: "OPERATING SYSTEM:"; font.pixelSize: 9; font.family: "Monospace"; color: "#888" }
                                        Text { text: "Umbrella OS 1.0 (x86_64)"; font.pixelSize: 11; font.bold: true; color: "#fff" }
                                    }

                                    ColumnLayout {
                                        spacing: 1
                                        Text { text: "TARGET DRIVE:"; font.pixelSize: 9; font.family: "Monospace"; color: "#888" }
                                        Text { text: "/dev/nvme0n1 (GPT Btrfs)"; font.pixelSize: 11; font.bold: true; color: "#00cc66" }
                                    }

                                    ColumnLayout {
                                        spacing: 1
                                        Text { text: "DEFAULT OPERATOR:"; font.pixelSize: 9; font.family: "Monospace"; color: "#888" }
                                        Text { text: root.userName + "@" + root.hostName; font.pixelSize: 11; font.bold: true; color: "#fff" }
                                    }
                                }
                            }

                            // Restart now toggle checkbox
                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: 10

                                Rectangle {
                                    width: 20
                                    height: 20
                                    radius: 4
                                    color: root.restartNowChecked ? "#cc0000" : "#1a0404"
                                    border.color: "#ff3333"
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: root.restartNowChecked ? "✓" : ""
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: "#ffffff"
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.restartNowChecked = !root.restartNowChecked
                                    }
                                }

                                Text {
                                    text: "Restart now"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "#ffffff"
                                }
                            }
                        }
                    }
                }

                // ============================================================
                // BOTTOM CALAMARES NAVIGATION BAR
                // ============================================================
                Rectangle {
                    Layout.fillWidth: true
                    height: 52
                    color: "#080101"

                    // Dividing Line
                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: "#2a0808"
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        spacing: 14

                        // Section status badge
                        Rectangle {
                            height: 26
                            Layout.preferredWidth: secBadgeText.contentWidth + 18
                            radius: 3
                            color: "#180303"
                            border.color: "#551111"
                            border.width: 1

                            Text {
                                id: secBadgeText
                                anchors.centerIn: parent
                                text: "STEP [ " + (root.currentSectionIndex + 1) + " / 8 ] : " + root.stepNames[root.currentSectionIndex].toUpperCase()
                                font.pixelSize: 10
                                font.bold: true
                                font.family: "Monospace"
                                color: "#ff3333"
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Cancel Button
                        Rectangle {
                            width: 80
                            height: 30
                            radius: 4
                            color: cancelMouse.containsMouse ? "#240404" : "#140202"
                            border.color: "#441111"
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                font.pixelSize: 11
                                color: "#cccccc"
                            }

                            MouseArea {
                                id: cancelMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Qt.quit()
                            }
                        }

                        // Back Button
                        Rectangle {
                            width: 80
                            height: 30
                            radius: 4
                            enabled: root.currentSectionIndex > 0 && root.currentSectionIndex !== 6
                            opacity: enabled ? 1.0 : 0.4
                            color: backMouse.containsMouse ? "#260606" : "#160303"
                            border.color: "#551111"
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: "◀ Back"
                                font.pixelSize: 11
                                color: "#ffffff"
                            }

                            MouseArea {
                                id: backMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: parent.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: root.prevSection()
                            }
                        }

                        // Next / Install / Done Button
                        Rectangle {
                            width: root.currentSectionIndex === 5 ? 120 : (root.currentSectionIndex === 7 ? 130 : 90)
                            height: 30
                            radius: 4
                            color: root.currentSectionIndex === 5 ? "#cc0000" : (nextMouse.containsMouse ? "#aa0000" : "#880000")
                            border.color: root.currentSectionIndex === 5 ? "#ff4444" : "#cc2222"
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: root.currentSectionIndex === 5 ? "Install Now ▶" : (root.currentSectionIndex === 7 ? "Done / Reboot" : (root.currentSectionIndex === 6 ? (root.installProgress >= 1.0 ? "Next ▶" : "Installing...") : "Next ▶"))
                                font.pixelSize: 11
                                font.bold: true
                                color: "#ffffff"
                            }

                            MouseArea {
                                id: nextMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.nextSection()
                            }
                        }
                    }
                }
            }
        }
    }

    // ========================================================================
    // MODAL DIALOGS (REBOOT SIMULATION)
    // ========================================================================
    Rectangle {
        id: rebootModal
        anchors.fill: parent
        color: "#d0000000"
        visible: false

        Rectangle {
            anchors.centerIn: parent
            width: 440
            height: 220
            radius: 8
            color: "#160303"
            border.color: "#cc0000"
            border.width: 1.5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                Text {
                    text: root.restartNowChecked ? "REBOOTING UMBRELLA OS NODE..." : "INSTALLATION FINISHED"
                    font.pixelSize: 14
                    font.bold: true
                    font.family: "Monospace"
                    color: "#ff2222"
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: root.restartNowChecked ?
                          "System will now restart into Umbrella OS (Red Queen Edition) on /dev/nvme0n1.\n\nAll security directives active. Live ISO unmounted." :
                          "You may now close the installer and explore the live Arch Linux environment."
                    font.pixelSize: 11
                    color: "#dddddd"
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 16

                    Rectangle {
                        width: 110
                        height: 32
                        radius: 4
                        color: "#cc0000"
                        Text { anchors.centerIn: parent; text: "OK / Exit"; font.pixelSize: 11; font.bold: true; color: "#fff" }
                        MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
                    }

                    Rectangle {
                        width: 110
                        height: 32
                        radius: 4
                        color: "#2a0808"
                        border.color: "#551111"
                        Text { anchors.centerIn: parent; text: "Back to UI"; font.pixelSize: 11; color: "#fff" }
                        MouseArea { anchors.fill: parent; onClicked: rebootModal.visible = false }
                    }
                }
            }
        }
    }
}
