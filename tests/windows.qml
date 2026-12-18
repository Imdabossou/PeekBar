// Opens as many small windows as the test asks for. The last one can go full screen.
import QtQuick
import QtQml
QtObject {
    readonly property int total: parseInt(Qt.application.arguments.slice(-2)[0])
    readonly property bool full: Qt.application.arguments.slice(-1)[0] === "full"
    property Instantiator windows: Instantiator {
        model: total
        Window { visible: true; title: "Test " + index + " & more"; width: 300; height: 200; color: "#204060"; visibility: full ? Window.FullScreen : Window.Windowed }
    }
}
