import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions

QuickToggleModel {
    id: root

    name: Translation.tr("Updates")
    toggled: Updates.installing || Updates.count > 0
    icon: (Updates.checking || Updates.installing) ? "sync" : (Updates.count > 0 ? "system_update" : "update")
    statusText: {
        if (Updates.message !== "")
            return Updates.message;
        if (Updates.installing)
            return Translation.tr("Updating...");
        if (Updates.checking)
            return Translation.tr("Checking...");
        if (Updates.count > 0)
            return Updates.count === 1 ? Translation.tr("1 update") : Translation.tr("%1 updates").arg(Updates.count);
        return Translation.tr("Up to date");
    }

    mainAction: () => {
        Updates.checkAndUpdate();
    }

    tooltipText: Updates.message !== "" ? Updates.message : Translation.tr("Check the ii-hina repo for updates and install them")
}
