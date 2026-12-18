// A window with something to drag. Says how each drag ended.
import QtQuick
Window {
    visible: true; visibility: Window.Maximized; title: "Source"; color: "#402060"
    Rectangle {
        id: box
        width: 200; height: 200; color: "orange"
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.MoveAction
        Drag.mimeData: { "text/plain": "hello" }
        Drag.active: handler.active
        Drag.onDragStarted: console.log("started")
        Drag.onDragFinished: action => console.log(action === Qt.IgnoreAction ? "kept" : "taken", action)
        DragHandler { id: handler; target: null }
    }
}
