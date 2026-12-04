// Central de Controle do Saxum — item 13.
//
// Um botão na barra abre este painel. Substitui rede + bluetooth +
// volume + bateria + brilho espalhados pela bandeja.
//
// ESTADO: esqueleto. A estrutura e o layout estão aqui; cada linha
// ainda precisa ser ligada ao backend real. Não foi compilado nem
// testado — não tenho Plasma 6 nesta máquina.
//
// Backends a ligar, um por linha:
//   rede      -> org.kde.plasma.networkmanagement
//   bluetooth -> org.kde.bluezqt
//   volume    -> org.kde.plasma.volume (PulseAudio)
//   brilho    -> org.kde.plasma.brightness
//   bateria   -> org.kde.plasma.batterymonitor / Solid

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // Badge de estado crítico vai aqui: o ícone muda quando falta
    // rede ou a bateria está crítica. É assim que macOS e GNOME
    // evitam poluir a barra com indicadores permanentes.
    Plasmoid.icon: "configure"

    preferredRepresentation: compactRepresentation

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth:  Kirigami.Units.gridUnit * 18
        Layout.preferredHeight: implicitHeight
        spacing: Kirigami.Units.smallSpacing

        // ── Interruptores ──
        Repeater {
            model: [
                { label: "Wi-Fi",     sub: "TODO: SSID atual",      icon: "network-wireless" },
                { label: "Bluetooth", sub: "TODO: estado do rádio", icon: "network-bluetooth" }
            ]
            delegate: RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                Kirigami.Icon {
                    source: modelData.icon
                    Layout.preferredWidth:  Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    PC.Label { text: modelData.label }
                    PC.Label {
                        text: modelData.sub
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                }
                QQC.Switch { /* TODO: ligar ao backend */ }
            }
        }

        Kirigami.Separator { Layout.fillWidth: true }

        // ── Controles contínuos ──
        Repeater {
            model: [
                { label: "Volume", icon: "audio-volume-high" },
                { label: "Brilho", icon: "brightnesssettings" }
            ]
            delegate: RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                Kirigami.Icon {
                    source: modelData.icon
                    Layout.preferredWidth:  Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }
                QQC.Slider {
                    Layout.fillWidth: true
                    from: 0; to: 100; value: 50
                    // TODO: ligar ao backend
                }
            }
        }

        Kirigami.Separator { Layout.fillWidth: true }

        // ── Atalhos para ajustes — item 21 ──
        //
        // Data/hora veio pra cá em vez de ficar no popup do relógio:
        // controle mora na Central, ponto. O popup do relógio fica
        // sendo só calendário, sem nenhum botão.
        //
        // Estilo de LINK, não de interruptor: data/hora é ajuste raro
        // e não deve competir visualmente com Wi-Fi e volume, que são
        // de uso diário.
        PC.Button {
            Layout.fillWidth: true
            flat: true
            text: "Data e hora"
            icon.name: "preferences-system-time"
            // TODO: kcmshell6 kcm_clock
            onClicked: Qt.openUrlExternally("saxum-ajustes://datetime")
        }

        PC.Button {
            Layout.fillWidth: true
            text: "Todos os ajustes"
            icon.name: "configure"
            onClicked: Qt.openUrlExternally("saxum-ajustes://")  // TODO
        }
    }
}
