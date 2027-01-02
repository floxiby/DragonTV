"""Use the exact upstream AetherEngine revision with simpler Swift expressions for Xcode 26."""
from pathlib import Path
src = Path('ios/AetherEngine/Sources/AetherEngine/Diagnostics/PerFrameBenchmark.swift')
s = src.read_text()
a = s.index('        let nals: [[UInt8]] = [[35 << 1, 1, 0x50], sei]')
b = s.index('\n    }', a)
src.write_text(s[:a] + """        // Dragon Stream: explicit byte types for the Swift 6.3 type checker.
        var nals: [[UInt8]] = [[70, 1, 0x50], sei]
        for i in 0 ..< 4 {
            var nal: [UInt8] = [38, 1]
            for offset in 0 ..< (sliceBytes / 4) {
                let pattern = UInt8(truncatingIfNeeded: offset &* 7 &+ i)
                let byte: UInt8 = (0x11 &+ pattern) | 1
                nal.append(byte)
            }
            nals.append(nal)
        }
        var packet = [UInt8]()
        for nal in nals {
            for shift in [24, 16, 8, 0] {
                packet.append(UInt8(truncatingIfNeeded: nal.count >> shift))
            }
            packet.append(contentsOf: nal)
        }
        return packet""" + s[b:])
proj = Path('ios/Runner.xcodeproj/project.pbxproj')
s = proj.read_text()
name = 'C40E203472430991A26271B6 /* XCRemoteSwiftPackageReference "AetherEngine" */'
a = s.index('\t\t' + name + ' = {')
b = s.index('\n\t\t};', a) + len('\n\t\t};')
assert '22179bb90bb688c704a1a4c72c2eadb893779785' in s[a:b]
s = s[:a] + s[b:]
anchor = '/* End XCLocalSwiftPackageReference section */'
assert s.count(anchor) == 1
s = s.replace(anchor, '\t\t' + name + ' = {\n\t\t\tisa = XCLocalSwiftPackageReference;\n\t\t\trelativePath = AetherEngine;\n\t\t};\n' + anchor)
proj.write_text(s.replace(name, name.replace('XCRemote', 'XCLocal')))

# Keep the KeyPath on the main actor, outside the generic map closure.
s = src.read_text()
expr = '            let sorted = steps.map { $0[keyPath: key] }.sorted()'
assert s.count(expr) == 1
src.write_text(s.replace(expr, """            var sorted: [Double] = []
            for value in steps {
                sorted.append(value[keyPath: key])
            }
            sorted.sort()"""))
