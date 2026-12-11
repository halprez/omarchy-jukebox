import QtQuick
import qs.Commons

// The bar icon: a lightning bolt in yellow-to-orange, after the classic
// Winamp mark. Drawn on a Canvas at the size shown, not from an SVG, so it
// stays sharp in the bar's ~12px slot.
Canvas {
  id: root

  property real iconSize: Style.font.icon
  property color topColor: "#FFE34D"
  property color bottomColor: "#F07A12"

  width: iconSize
  height: iconSize
  implicitWidth: iconSize
  implicitHeight: iconSize
  antialiasing: true

  // Corners of the bolt on a 100 x 100 grid.
  readonly property var points: [[58, 0], [90, 0], [64, 38], [88, 38], [26, 100], [42, 54], [14, 54]]

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var s = Math.min(width, height) / 100
    var gradient = ctx.createLinearGradient(0, 0, 0, height)
    gradient.addColorStop(0, topColor)
    gradient.addColorStop(1, bottomColor)
    ctx.fillStyle = gradient
    ctx.beginPath()
    ctx.moveTo(points[0][0] * s, points[0][1] * s)
    for (var i = 1; i < points.length; i++) ctx.lineTo(points[i][0] * s, points[i][1] * s)
    ctx.closePath()
    ctx.fill()
  }

  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()
  onTopColorChanged: requestPaint()
  onBottomColorChanged: requestPaint()
}
