// Delta XY — plugin para QField
// Muestra ΔX y ΔY (destino − posición actual) en tiempo real durante la navegación/replanteo.
// ΔX > 0 → moverse al Este, ΔX < 0 → al Oeste
// ΔY > 0 → moverse al Norte, ΔY < 0 → al Sur
// Las coordenadas están en el SRC del proyecto (p. ej. UTM 19S), igual que el panel de Navegación.

import QtQuick
import QtQuick.Controls

Item {
  id: plugin

  property var mainWindow: iface.mainWindow()
  property var navigation: iface.findItemByObjectName('navigation')

  // Decimales a mostrar (3 = milímetros)
  property int decimales: 3

  // ---- Cálculo ----
  property bool hayDatos: {
    if (!navigation || !navigation.isActive)
      return false
    const d = navigation.destination
    const l = navigation.location
    if (!d || !l)
      return false
    return isFinite(d.x) && isFinite(d.y) && isFinite(l.x) && isFinite(l.y)
  }

  property real dx: hayDatos ? navigation.destination.x - navigation.location.x : NaN
  property real dy: hayDatos ? navigation.destination.y - navigation.location.y : NaN
  property real dz: {
    if (!hayDatos)
      return NaN
    const dz = navigation.destination.z - navigation.location.z
    return isFinite(dz) ? dz : NaN
  }

  function fmt(v) {
    if (!isFinite(v))
      return '—'
    return (v >= 0 ? '+' : '−') + Math.abs(v).toFixed(decimales) + ' m'
  }

  function rumboX(v) {
    if (!isFinite(v)) return ''
    if (Math.abs(v) < 0.0005) return '✓'
    return v > 0 ? '→ Este' : '← Oeste'
  }

  function rumboY(v) {
    if (!isFinite(v)) return ''
    if (Math.abs(v) < 0.0005) return '✓'
    return v > 0 ? '↑ Norte' : '↓ Sur'
  }

  function rumboZ(v) {
    if (!isFinite(v)) return ''
    if (Math.abs(v) < 0.0005) return '✓'
    return v > 0 ? '↑ Arriba' : '↓ Abajo'
  }

  Component.onCompleted: {
    if (!navigation) {
      mainWindow.displayToast('Delta XY: no se encontró el objeto de navegación')
    }
    iface.addItemToPluginsToolbar(botonDelta)
  }

  // ---- Botón en la barra de plugins ----
  Rectangle {
    id: botonDelta
    width: 48
    height: 48
    radius: 24
    color: panelDelta.visible ? '#80CC28' : '#4D4D4D'

    Text {
      anchors.centerIn: parent
      text: 'ΔXY'
      color: 'white'
      font.bold: true
      font.pixelSize: 13
    }

    MouseArea {
      anchors.fill: parent
      onClicked: panelDelta.visible = !panelDelta.visible
    }
  }

  // ---- Panel flotante (se puede arrastrar) ----
  Rectangle {
    id: panelDelta
    parent: mainWindow.contentItem
    visible: true
    z: 1000
    width: 250
    height: columna.implicitHeight + 20
    x: (parent.width - width) / 2
    y: 70
    radius: 10
    color: '#E6FFFFFF'
    border.color: hayDatos ? '#80CC28' : '#999999'
    border.width: 2

    MouseArea {
      anchors.fill: parent
      drag.target: panelDelta
      drag.minimumX: 0
      drag.minimumY: 0
      drag.maximumX: panelDelta.parent.width - panelDelta.width
      drag.maximumY: panelDelta.parent.height - panelDelta.height
    }

    Column {
      id: columna
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: 10
      spacing: 4

      Text {
        text: hayDatos ? 'Replanteo — destino − posición' : 'Sin destino o sin posición GNSS'
        font.pixelSize: 12
        color: '#555555'
      }

      Repeater {
        model: [
          { etiqueta: 'ΔX', valor: plugin.dx, sentido: plugin.rumboX(plugin.dx), color: '#D85A30' },
          { etiqueta: 'ΔY', valor: plugin.dy, sentido: plugin.rumboY(plugin.dy), color: '#378ADD' },
          { etiqueta: 'ΔZ', valor: plugin.dz, sentido: plugin.rumboZ(plugin.dz), color: '#7F77DD' }
        ]

        Row {
          spacing: 8
          visible: modelData.etiqueta !== 'ΔZ' || isFinite(modelData.valor)

          Text {
            width: 32
            text: modelData.etiqueta
            font.bold: true
            font.pixelSize: 18
            color: modelData.color
          }
          Text {
            width: 120
            text: plugin.fmt(modelData.valor)
            font.pixelSize: 18
            font.family: 'monospace'
            horizontalAlignment: Text.AlignRight
            color: '#222222'
          }
          Text {
            text: modelData.sentido
            font.pixelSize: 14
            color: '#444444'
            anchors.verticalCenter: parent.verticalCenter
          }
        }
      }
    }
  }
}
