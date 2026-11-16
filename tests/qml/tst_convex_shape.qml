import QtQuick
import QtTest
import qs.VisualFixture

TestCase {
    name: "OriginalConvexGeometry"
    Component { id: shapeFactory; ConvexShape { width: 200; height: 40; enableShadow: false } }
    function test_invalid_extent_is_empty() {
        let shape = createTemporaryObject(shapeFactory, this)
        compare(shape.getPath(0,40,50,80,60,50,8,18,16,16,40,40,16), "")
    }
    function test_segment_landmarks() {
        let shape = createTemporaryObject(shapeFactory, this)
        let p = shape.getPath(200,40,50,80,60,50,8,18,16,16,40,40,16)
        verify(p.startsWith("M 0 0 L 0 40 "))
        verify(p.includes("L 80 8 "))
        verify(p.includes("L 150 8 "))
        verify(p.endsWith("L 200 40 L 200 0 Z"))
        compare((p.match(/C /g) || []).length, 8)
    }
}
