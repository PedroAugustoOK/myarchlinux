pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

PackagePanel {
    id: installer

    required property string source
    required property string outputName
    required property int terminalHeightLimit
    property string aurRevision: ""
    property bool staleArchive: false
    flatpakSource: source === "flatpak"
    live: true
    remoteSearch: source === "aur"
    showsRecipe: remoteSearch
    heading: flatpakSource ? "Flatpak" : remoteSearch ? "AUR" : qsTr("Pacotes oficiais")
    catalog: packageTarget ? (detailQuery.value ? [detailQuery.value] : [])
        : (flatpakSource ? catalogQuery.value?.rows : catalogQuery.value) ?? []
    needsCatalogSource: flatpakSource && catalogQuery.value?.needsRemote === true
    catalogBusy: packageTarget ? detailQuery.busy
        : catalogQuery.busy || setupQuery.busy || (refreshQuery.busy && !catalog.length
            && (flatpakSource || (remoteSearch && query.length >= 2)))
    catalogError: packageTarget ? detailQuery.error : setupQuery.error || catalogQuery.error
        || ((flatpakSource || (query.length >= 2 && !catalog.length)) ? refreshQuery.error : "")
    catalogNotice: !packageTarget && staleArchive ? qsTr("Catálogo salvo") : ""
    metadata: detailQuery.value
    detailsBusy: detailQuery.busy
    detailsError: detailQuery.error
    recipeText: recipeQuery.value ?? ""
    recipeError: recipeQuery.error || detailsError
    recipeBusy: recipeQuery.busy || (recipeVisible && detailsBusy)
    transactionBusy: transactionQuery.busy

    onAboutToShow: refreshCatalog()
    onReviewRequested: transactionQuery.request = ["plan", source, ...marked]
    onCatalogSourceRequested: setupQuery.request = ["setup-flatpak"]
    onLaunchRequested: transactionQuery.request = ["launch", "--width", String(Math.round(width)),
        "--height", String(Math.min(Math.round(height), terminalHeightLimit)),
        "--monitor", outputName, source, review.review, ...marked]
    onClosed: transactionQuery.request = []
    onRetryRequested: {
        if (recipeVisible && recipeError) {
            if (detailsError)
                detailQuery.reload(false)
            else
                recipeQuery.reload(false)
        } else if (detailsError) {
            detailQuery.reload(false)
        } else if (setupQuery.error && needsCatalogSource) {
            setupQuery.request = ["setup-flatpak"]
        } else {
            refreshCatalog()
            catalogQuery.reload(true)
        }
    }

    function refreshCatalog() {
        if (packageTarget || (!remoteSearch && !flatpakSource) || refreshQuery.busy)
            return
        if (refreshQuery.request.length)
            refreshQuery.reload(false)
        else
            refreshQuery.request = [flatpakSource ? "refresh-flatpak" : "refresh-aur"]
    }

    Query {
        id: refreshQuery
        cancelStale: false
        onCompleted: {
            if (value?.revision) {
                installer.aurRevision = value.revision
                installer.staleArchive = value.stale === true
            }
            if (value?.updated && installer.visible)
                catalogQuery.reload(true)
            // Clear the successful request while preserving a failure for Retry.
            if (value)
                request = []
        }
    }

    Query {
        id: setupQuery
        cancelStale: false
        onCompleted: {
            const failure = error
            if (value?.added) {
                catalogQuery.reload(false)
                installer.refreshCatalog()
            }
            request = []
            error = failure
        }
    }

    Query {
        id: catalogQuery
        keepValue: !installer.remoteSearch
        sourceRevision: installer.aurRevision
        request: !installer.visible || installer.packageTarget ? [] : installer.flatpakSource ? ["flatpak-catalog"]
            : !installer.remoteSearch ? ["catalog"]
            : installer.query.length >= 2 ? ["search", "--", installer.query] : []
        interval: installer.remoteSearch ? (installer.aurRevision ? 45 : 180) : 0
    }

    Query {
        id: detailQuery
        sourceRevision: installer.aurRevision
        interval: installer.remoteSearch && !installer.aurRevision && !installer.packageTarget ? 75 : 0
        request: !installer.visible ? [] : installer.packageTarget ? ["details", installer.packageTarget]
            : installer.selection ? [installer.flatpakSource ? "flatpak-details" : "details",
                installer.entryKey(installer.selection)] : []
    }

    Query {
        id: recipeQuery
        request: installer.visible && installer.recipeVisible && installer.metadata?.base
            ? ["recipe", installer.metadata.base] : []
    }

    Query {
        id: transactionQuery
        cancelStale: false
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
        visible: false

        property int interval: 0
        property bool keepValue: false
        property bool cancelStale: true
        property string sourceRevision: ""
        property var request: []
        property var value: null
        property string error: ""
        property int revision: 0
        readonly property bool busy: request.length > 0 && (delay.running || worker.running
            || worker.revision !== revision)
        signal completed()

        onRequestChanged: reload(keepValue)
        onSourceRevisionChanged: if (request.length) reload(true)

        function reload(retainValue: bool) {
            revision += 1
            if (!retainValue)
                value = null
            error = ""
            if (cancelStale && worker.running)
                worker.signal(15)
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
