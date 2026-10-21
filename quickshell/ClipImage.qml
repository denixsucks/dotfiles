import QtQuick
import Quickshell.Widgets

ClippingRectangle {
    id: root
    property alias source: image.source
    color: "transparent"
    Image {
        id: image
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize: Qt.size(320, 180)
    }
}
