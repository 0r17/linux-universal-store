import QtQuick 2.15
import QtQuick.Controls 2.15

ApplicationWindow {
    visible: true
    width: 1000
    height: 700
    title: "Loja Linux - Prototype"

    Column {
        anchors.fill: parent
        spacing: 8
        padding: 12

        TextField {
            id: search
            placeholderText: "Buscar apps..."
            width: parent.width
        }

        GridView {
            id: grid
            model: ListModel {
                ListElement { name: "vscode"; title: "VS Code"; desc: "Editor daora" }
                ListElement { name: "firefox"; title: "Firefox"; desc: "Navegador" }
                ListElement { name: "gimp"; title: "GIMP"; desc: "Editor imagem" }
                ListElement { name: "spotify"; title: "Spotify"; desc: "Música" }
            }
            cellWidth: 220
            cellHeight: 140
            width: parent.width
            height: parent.height - 120
            delegate: Rectangle {
                width: 200; height: 120; radius: 8
                color: "#ffffff"
                border.color: "#ddd"
                Column {
                    anchors.fill: parent
                    anchors.margins: 10
                    Text { text: title; font.bold: true }
                    Text { text: desc; font.pixelSize: 12; color: "#666" }
                    Row { spacing: 8; anchors.horizontalCenter: parent.horizontalCenter
                        Button {
                            text: "Instalar"
                            onClicked: {
                                backend.install_package(name)
                                toastPopup.open("Iniciando instalação de " + title)
                            }
                        }
                        ProgressBar {
                            id: pbar
                            value: 0
                            width: 100
                        }
                    }
                }

                Connections {
                    target: backend
                    onInstallProgress: {
                        if (pkg_name === name) pbar.value = progress/100
                    }
                }
            }
        }
    }

    // pequeno toast
    Popup {
        id: toastPopup
        x: parent.width/2 - width/2
        y: 40
        width: 300; height: 40
        Rectangle { anchors.fill: parent; color: "#333"; radius: 6
            Text { anchors.centerIn: parent; color: "white"; text: toastPopup.title }
        }
        property string title: ""
        function open(msg) { title = msg; visible = true; Qt.callLater(()=> visible = false, 2000) }
    }
}

