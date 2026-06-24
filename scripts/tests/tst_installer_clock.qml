import QtQuick
import QtTest

TestCase {
    name: "InstallerClock"

    function test_standardTime_data() {
        return [
            {tag: "New York summer", city: "New York", expected: "07:00:00"},
            {tag: "India half hour", city: "Kolkata", expected: "17:30:00"},
            {tag: "Adelaide standard offset", city: "Adelaide", expected: "21:30:00"},
            {tag: "Auckland next day", city: "Auckland", expected: "00:00:00"}
        ]
    }

    function test_standardTime(data) {
        const loader = createTemporaryObject(installer, null)
        verify(loader)
        const preview = loader.item
        verify(preview)
        preview.selectCityByName(data.city)
        preview.updateCityClock(new Date("2026-07-10T12:00:00Z"))
        compare(preview.selectedCityStandardTime, data.expected)
    }

    Component { id: installer; Loader { source: "../preview-installer.qml" } }
}
