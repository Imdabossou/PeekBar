// Asks for attention after a while.
import QtQuick
Window { visible: true; width: 300; height: 200; title: "Caller"; Timer { interval: 8000; running: true; onTriggered: alert(0) } }
