pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

PackagePanel {
    id: installer

    required property string source
    live: true
    remoteSearch: source === "aur"
    showsRecipe: remoteSearch
    heading: remoteSearch ? "AUR" : qsTr("Pacotes oficiais")
    catalog: catalogQuery.value ?? []
    catalogBusy: catalogQuery.busy
    catalogError: catalogQuery.error
    metadata: detailQuery.value
    detailsBusy: detailQuery.busy
    detailsError: detailQuery.error
    recipeText: recipeQuery.value ?? ""
    recipeError: recipeQuery.error
    recipeBusy: recipeQuery.busy
    transactionBusy: transactionQuery.busy

    onReviewRequested: transactionQuery.request = ["plan", source, ...marked]
    onLaunchRequested: transactionQuery.request = ["launch", source, review.review, ...marked]
    onClosed: transactionQuery.request = []

    Query {
        id: catalogQuery
        request: !installer.visible ? [] : !installer.remoteSearch ? ["catalog"]
            : installer.query.length >= 2 ? ["search", "--", installer.query] : []
        interval: installer.remoteSearch ? 240 : 0
    }

    Query {
        id: detailQuery
        interval: 90
        request: installer.visible && installer.selection
            ? ["details", installer.entryKey(installer.selection)] : []
    }

    Query {
        id: recipeQuery
        request: installer.visible && installer.recipeVisible && installer.metadata?.base
            ? ["recipe", installer.metadata.base] : []
    }

    Query {
        id: transactionQuery
        onCompleted: {
            if (error) {
                installer.feedback = error
            } else if (value?.started) {
                installer.close()
            } else {
                installer.review = value
            }
            request = []
        }
    }

    component Query: Item {
        id: query

        property int interval: 0
        property var request: []
        property var value: null
        property string error: ""
        property int revision: 0
        readonly property bool busy: request.length > 0 && (delay.running || worker.running
            || worker.revision !== revision)
        signal completed()

        onRequestChanged: {
            revision += 1
            value = null
            error = ""
            if (request.length)
                delay.restart()
            else
                delay.stop()
        }

        Timer {
            id: delay
            interval: query.interval
            onTriggered: if (!worker.running) worker.start()
        }

        Process {
            id: worker
            property int revision: -1
            stdout: StdioCollector { id: result }
            stderr: StdioCollector { id: errors }

            function start() {
                if (!query.request.length || revision === query.revision)
                    return
                revision = query.revision
                command = ["/usr/bin/python3", Quickshell.shellDir + "/package_installer.py", ...query.request]
                running = true
            }

            onExited: (code, status) => {
                if (revision !== query.revision) {
                    if (!delay.running)
                        Qt.callLater(worker.start)
                    return
                }
                if (code === 0 && status === 0) {
                    try {
                        query.value = JSON.parse(result.text)
                    } catch (error) {
                        query.error = qsTr("Resposta inválida do instalador.")
                    }
                } else {
                    query.error = errors.text.trim() || qsTr("Falha na consulta de pacotes.")
                }
                query.completed()
            }
        }
    }
}
