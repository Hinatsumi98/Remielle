pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

FocusScope {
    id: root
    property bool drawing: true
    property bool saving: false
    property string tool: "pen"
    property color ink: root.inks[0]
    property int size: 5
    property var strokes: [] // { tool, color, size, points: [[x, y], ...] }
    property var current: null
    readonly property var inks: ["#ff4f7b", "#ffd24a", "#5fe08a", "#58b7ff", "#ffffff", "#15131a"]
    readonly property alias toolbar: bar
    signal close
    signal save
    signal drawingToggled

    function undo() {
        root.strokes = root.strokes.slice(0, -1);
        done.requestPaint();
    }
    function clear() {
        root.strokes = [];
        done.requestPaint();
    }
    function erase(x, y) {
        const left = root.strokes.filter(stroke => !root.touches(stroke, x, y));
        if (left.length === root.strokes.length) return;
        root.strokes = left;
        done.requestPaint();
    }
    function touches(stroke, x, y) {
        const reach = 10 + stroke.size;
        let points = stroke.points;
        const [a, b] = [points[0], points[points.length - 1]];
        if (stroke.tool === "box") points = [a, [b[0], a[1]], b, [a[0], b[1]], a];
        return points.some((point, i) => {
            const from = points[Math.max(0, i - 1)];
            const dx = point[0] - from[0], dy = point[1] - from[1], length = dx * dx + dy * dy;
            const along = length === 0 ? 0 : Math.max(0, Math.min(1, ((x - from[0]) * dx + (y - from[1]) * dy) / length));
            return Math.hypot(x - from[0] - along * dx, y - from[1] - along * dy) < reach;
        });
    }

    function paint(ctx, stroke) {
        const points = stroke.points, first = points[0], last = points[points.length - 1];
        ctx.save();
        ctx.strokeStyle = ctx.fillStyle = stroke.color;
        ctx.lineWidth = stroke.tool === "marker" ? stroke.size * 4 : stroke.size;
        ctx.globalAlpha = stroke.tool === "marker" ? 0.4 : 1;
        ctx.lineCap = ctx.lineJoin = "round";
        ctx.beginPath();
        if (stroke.tool === "box") {
            ctx.rect(Math.min(first[0], last[0]), Math.min(first[1], last[1]), Math.abs(last[0] - first[0]), Math.abs(last[1] - first[1]));
            ctx.stroke();
        } else if (stroke.tool === "arrow") {
            const angle = Math.atan2(last[1] - first[1], last[0] - first[0]), head = 10 + stroke.size * 2.5;
            ctx.moveTo(first[0], first[1]);
            ctx.lineTo(last[0], last[1]);
            for (const side of [-0.5, 0.5]) {
                ctx.moveTo(last[0], last[1]);
                ctx.lineTo(last[0] - head * Math.cos(angle + side), last[1] - head * Math.sin(angle + side));
            }
            ctx.stroke();
        } else if (points.length === 1) {
            ctx.arc(first[0], first[1], ctx.lineWidth / 2, 0, 2 * Math.PI);
            ctx.fill();
        } else { // Through the middle of each pair of points, which smooths the line
            ctx.moveTo(first[0], first[1]);
            for (let i = 1; i < points.length - 1; i++)
                ctx.quadraticCurveTo(points[i][0], points[i][1], (points[i][0] + points[i + 1][0]) / 2, (points[i][1] + points[i + 1][1]) / 2);
            ctx.lineTo(last[0], last[1]);
            ctx.stroke();
        }
        ctx.restore();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) root.close();
        else if (event.key === Qt.Key_Z && (event.modifiers & Qt.ControlModifier)) root.undo();
        else if (event.key === Qt.Key_Delete) root.clear();
        else return;
        event.accepted = true;
    }

    Canvas {
        id: done
        anchors.fill: parent
        onPaint: {
            const ctx = done.getContext("2d");
            ctx.reset();
            for (const stroke of root.strokes) root.paint(ctx, stroke);
        }
    }
    Canvas { // Only the line being drawn, so long drawings stay quick
        id: live
        anchors.fill: parent
        onPaint: {
            const ctx = live.getContext("2d");
            ctx.reset();
            if (root.current) root.paint(ctx, root.current);
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.drawing
        cursorShape: Qt.CrossCursor
        onPressed: mouse => {
            if (root.tool === "eraser") return root.erase(mouse.x, mouse.y);
            root.current = { tool: root.tool, color: String(root.ink), size: root.size, points: [[mouse.x, mouse.y]] };
            live.requestPaint();
        }
        onPositionChanged: mouse => {
            if (root.tool === "eraser") return root.erase(mouse.x, mouse.y);
            if (!root.current) return;
            root.current.points.push([mouse.x, mouse.y]);
            live.requestPaint();
        }
        onReleased: {
            if (!root.current) return;
            root.strokes = [...root.strokes, root.current];
            root.current = null;
            done.requestPaint();
            live.requestPaint();
        }
    }

    Rectangle {
        id: bar
        visible: !root.saving
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
            bottomMargin: 30
        }
        width: row.implicitWidth + 24
        height: 54
        radius: height / 2
        color: Appearance.glass.panelStrong
        border.width: 1
        border.color: Appearance.glass.borderAccent
        MouseArea { // Not drawing under the toolbar
            anchors.fill: parent
        }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 4
            Repeater {
                model: [
                    { id: "pen", icon: "edit", name: Translation.tr("Pen") },
                    { id: "marker", icon: "ink_highlighter", name: Translation.tr("Highlighter") },
                    { id: "arrow", icon: "north_east", name: Translation.tr("Arrow") },
                    { id: "box", icon: "rectangle", name: Translation.tr("Box") },
                    { id: "eraser", icon: "ink_eraser", name: Translation.tr("Eraser") }
                ]
                delegate: DrawButton {
                    required property var modelData
                    symbol: modelData.icon
                    hint: modelData.name
                    toggled: root.tool === modelData.id
                    onClicked: root.tool = modelData.id
                }
            }
            Repeater {
                model: root.inks
                delegate: Rectangle {
                    id: dot
                    required property string modelData
                    readonly property bool current: Qt.colorEqual(root.ink, dot.modelData)
                    Layout.leftMargin: 2
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: 12
                    color: dot.modelData
                    border.width: dot.current ? 3 : 1
                    border.color: dot.current ? Appearance.colors.colPrimary : Appearance.glass.border
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.ink = dot.modelData
                    }
                }
            }
            DrawButton {
                Layout.leftMargin: 4
                symbol: "line_weight"
                hint: Translation.tr("Thickness: %1").arg(root.size)
                onClicked: root.size = { 3: 5, 5: 9, 9: 16 }[root.size] ?? 3
            }
            DrawButton {
                symbol: "undo"
                hint: Translation.tr("Undo (Ctrl+Z)")
                enabled: root.strokes.length > 0
                onClicked: root.undo()
            }
            DrawButton {
                symbol: "delete"
                hint: Translation.tr("Clear (Delete)")
                enabled: root.strokes.length > 0
                onClicked: root.clear()
            }
            DrawButton {
                symbol: root.drawing ? "touch_app" : "draw"
                hint: root.drawing ? Translation.tr("Use the apps below") : Translation.tr("Draw again")
                onClicked: root.drawingToggled()
            }
            DrawButton {
                symbol: "save"
                hint: Translation.tr("Save and copy")
                onClicked: {
                    root.saving = true;
                    root.save();
                }
            }
            DrawButton {
                symbol: "close"
                hint: Translation.tr("Close (Esc)")
                onClicked: root.close()
            }
        }
    }
}
