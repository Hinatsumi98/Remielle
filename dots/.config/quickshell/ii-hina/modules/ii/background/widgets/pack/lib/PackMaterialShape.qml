import qs.modules.common.widgets.shapes
import "../../../../../common/widgets/shapes/material-shapes.js" as MaterialShapes
import QtQuick
import qs.services

PackCachedShapeCanvas {
    id: root
    enum Shape {
        Circle,
        Square,
        Slanted,
        Arch,
        Fan,
        Arrow,
        SemiCircle,
        Oval,
        Pill,
        Triangle,
        Diamond,
        ClamShell,
        Pentagon,
        Gem,
        Sunny,
        VerySunny,
        Cookie4Sided,
        Cookie6Sided,
        Cookie7Sided,
        Cookie9Sided,
        Cookie12Sided,
        Ghostish,
        Clover4Leaf,
        Clover8Leaf,
        Burst,
        SoftBurst,
        Boom,
        SoftBoom,
        Flower,
        Puffy,
        PuffyDiamond,
        PixelCircle,
        PixelTriangle,
        Bun,
        Heart
    }

    readonly property var shapeMap: ({
        "Circle": PackMaterialShape.Shape.Circle,
        "Square": PackMaterialShape.Shape.Square,
        "Slanted": PackMaterialShape.Shape.Slanted,
        "Circle": PackMaterialShape.Shape.Circle,
        "Square": PackMaterialShape.Shape.Square,
        "Slanted": PackMaterialShape.Shape.Slanted,
        "Arch": PackMaterialShape.Shape.Arch,
        "Fan": PackMaterialShape.Shape.Fan,
        "Arrow": PackMaterialShape.Shape.Arrow,
        "SemiCircle": PackMaterialShape.Shape.SemiCircle,
        "Oval": PackMaterialShape.Shape.Oval,
        "Pill": PackMaterialShape.Shape.Pill,
        "Triangle": PackMaterialShape.Shape.Triangle,
        "Diamond": PackMaterialShape.Shape.Diamond,
        "ClamShell": PackMaterialShape.Shape.ClamShell,
        "Pentagon": PackMaterialShape.Shape.Pentagon,
        "Gem": PackMaterialShape.Shape.Gem,
        "Sunny": PackMaterialShape.Shape.Sunny,
        "VerySunny": PackMaterialShape.Shape.VerySunny,
        "Cookie4Sided": PackMaterialShape.Shape.Cookie4Sided,
        "Cookie6Sided": PackMaterialShape.Shape.Cookie6Sided,
        "Cookie7Sided": PackMaterialShape.Shape.Cookie7Sided,
        "Cookie9Sided": PackMaterialShape.Shape.Cookie9Sided,
        "Cookie12Sided": PackMaterialShape.Shape.Cookie12Sided,
        "Ghostish": PackMaterialShape.Shape.Ghostish,
        "Clover4Leaf": PackMaterialShape.Shape.Clover4Leaf,
        "Clover8Leaf": PackMaterialShape.Shape.Clover8Leaf,
        "Burst": PackMaterialShape.Shape.Burst,
        "SoftBurst": PackMaterialShape.Shape.SoftBurst,
        "Boom": PackMaterialShape.Shape.Boom,
        "SoftBoom": PackMaterialShape.Shape.SoftBoom,
        "Flower": PackMaterialShape.Shape.Flower,
        "Puffy": PackMaterialShape.Shape.Puffy,
        "PuffyDiamond": PackMaterialShape.Shape.PuffyDiamond,
        "PixelCircle": PackMaterialShape.Shape.PixelCircle,
        "PixelTriangle": PackMaterialShape.Shape.PixelTriangle,
        "Bun": PackMaterialShape.Shape.Bun,
        "Heart": PackMaterialShape.Shape.Heart
    })

    function getShape(str) {
        return shapeMap[str] !== undefined
            ? shapeMap[str]
            : PackMaterialShape.Shape.Circle // fallback
    }

    property string shapeString
    property var shape
    property double implicitSize
    implicitHeight: implicitSize
    implicitWidth: implicitSize
    polygonIsNormalized: true

    /**
     * Rotation pivot.
     *
     * `RoundedPolygon.normalized()` fits a shape's *bounding box* into the unit
     * square, which is not the same as centring it on its rotational centre.
     * Even-symmetry shapes land exactly on 0.5; odd-symmetry ones do not — a
     * 7-sided cookie sits 1.2% of its size low, a gem 2%, a triangle 11%.
     * `rotation` pivots on the item's centre, so those shapes orbit that point
     * instead of spinning in place, and the whole silhouette sliding together
     * reads as a wobble well below a pixel.
     *
     * Re-anchoring the *paint* instead would push the shape out of its box (a
     * triangle would have to shrink by a tenth to fit again), changing how every
     * static shape lays out. So the pivot moves and the picture does not: the
     * item's own rotation is undone and re-applied about the polygon's real
     * centre. Both angles are zero whenever `rotation` is, so every caller that
     * never spins is untouched.
     *
     * This lives here rather than in ShapeCanvas because `shapes/` is a git
     * submodule (end-4/rounded-polygon-qmljs) and a fix left in there would be
     * lost on the next submodule update. It assumes the default
     * `transformOrigin` (Item.Center), and a caller that assigns its own
     * `transform` list replaces this one and opts out — which is what the two
     * that do already wanted.
     */
    readonly property real paintScale: root.polygonIsNormalized ? Math.min(root.width, root.height) : 1
    readonly property real pivotX: ((root.roundedPolygon?.centerX ?? 0.5) + root.xOffset) * root.paintScale
    readonly property real pivotY: ((root.roundedPolygon?.centerY ?? 0.5) + root.yOffset) * root.paintScale

    transform: [
        Rotation {
            origin.x: root.width / 2
            origin.y: root.height / 2
            angle: -root.rotation
        },
        Rotation {
            origin.x: root.pivotX
            origin.y: root.pivotY
            angle: root.rotation
        }
    ]

    onShapeStringChanged: {
        if (!shapeString) return
        shape = getShape(shapeString)
    }

    roundedPolygon: {
        switch (root.shape) {
            case PackMaterialShape.Shape.Circle: return MaterialShapes.getCircle();
            case PackMaterialShape.Shape.Square: return MaterialShapes.getSquare();
            case PackMaterialShape.Shape.Slanted: return MaterialShapes.getSlanted();
            case PackMaterialShape.Shape.Arch: return MaterialShapes.getArch();
            case PackMaterialShape.Shape.Fan: return MaterialShapes.getFan();
            case PackMaterialShape.Shape.Arrow: return MaterialShapes.getArrow();
            case PackMaterialShape.Shape.SemiCircle: return MaterialShapes.getSemiCircle();
            case PackMaterialShape.Shape.Oval: return MaterialShapes.getOval();
            case PackMaterialShape.Shape.Pill: return MaterialShapes.getPill();
            case PackMaterialShape.Shape.Triangle: return MaterialShapes.getTriangle();
            case PackMaterialShape.Shape.Diamond: return MaterialShapes.getDiamond();
            case PackMaterialShape.Shape.ClamShell: return MaterialShapes.getClamShell();
            case PackMaterialShape.Shape.Pentagon: return MaterialShapes.getPentagon();
            case PackMaterialShape.Shape.Gem: return MaterialShapes.getGem();
            case PackMaterialShape.Shape.Sunny: return MaterialShapes.getSunny();
            case PackMaterialShape.Shape.VerySunny: return MaterialShapes.getVerySunny();
            case PackMaterialShape.Shape.Cookie4Sided: return MaterialShapes.getCookie4Sided();
            case PackMaterialShape.Shape.Cookie6Sided: return MaterialShapes.getCookie6Sided();
            case PackMaterialShape.Shape.Cookie7Sided: return MaterialShapes.getCookie7Sided();
            case PackMaterialShape.Shape.Cookie9Sided: return MaterialShapes.getCookie9Sided();
            case PackMaterialShape.Shape.Cookie12Sided: return MaterialShapes.getCookie12Sided();
            case PackMaterialShape.Shape.Ghostish: return MaterialShapes.getGhostish();
            case PackMaterialShape.Shape.Clover4Leaf: return MaterialShapes.getClover4Leaf();
            case PackMaterialShape.Shape.Clover8Leaf: return MaterialShapes.getClover8Leaf();
            case PackMaterialShape.Shape.Burst: return MaterialShapes.getBurst();
            case PackMaterialShape.Shape.SoftBurst: return MaterialShapes.getSoftBurst();
            case PackMaterialShape.Shape.Boom: return MaterialShapes.getBoom();
            case PackMaterialShape.Shape.SoftBoom: return MaterialShapes.getSoftBoom();
            case PackMaterialShape.Shape.Flower: return MaterialShapes.getFlower();
            case PackMaterialShape.Shape.Puffy: return MaterialShapes.getPuffy();
            case PackMaterialShape.Shape.PuffyDiamond: return MaterialShapes.getPuffyDiamond();
            case PackMaterialShape.Shape.PixelCircle: return MaterialShapes.getPixelCircle();
            case PackMaterialShape.Shape.PixelTriangle: return MaterialShapes.getPixelTriangle();
            case PackMaterialShape.Shape.Bun: return MaterialShapes.getBun();
            case PackMaterialShape.Shape.Heart: return MaterialShapes.getHeart();
            default: return MaterialShapes.getCircle();
        }
    }
}
