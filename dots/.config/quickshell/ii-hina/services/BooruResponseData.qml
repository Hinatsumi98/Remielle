import qs.modules.common
import QtQuick

/**
 * A booru response page.
 */
QtObject {
    property int page
    property var images
    property string message
    property bool hasMore: true
}
