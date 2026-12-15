import AppKit
let directory=URL(fileURLWithPath:CommandLine.arguments[1])
for points in [16,32,128,256,512] {
    for scale in [1,2] {
        let size=points*scale
        let image=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:size,pixelsHigh:size,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:image)
        let c=NSGraphicsContext.current!.cgContext
        c.scaleBy(x:Double(size)/1024,y:Double(size)/1024)
        NSColor(srgbRed:0.125,green:0.14,blue:0.17,alpha:1).setFill()
        NSBezierPath(roundedRect:NSRect(x:70,y:70,width:884,height:884),xRadius:204,yRadius:204).fill()
        let steel=NSColor(srgbRed:0.57,green:0.70,blue:0.87,alpha:1)
        steel.setFill()
        let path=NSBezierPath()
        path.move(to:NSPoint(x:278,y:630));path.line(to:NSPoint(x:766,y:630))
        path.line(to:NSPoint(x:716,y:546));path.line(to:NSPoint(x:228,y:546));path.close();path.fill()
        let stem=NSBezierPath()
        stem.move(to:NSPoint(x:440,y:780));stem.line(to:NSPoint(x:567,y:780))
        stem.line(to:NSPoint(x:567,y:370))
        stem.curve(to:NSPoint(x:665,y:306),controlPoint1:NSPoint(x:567,y:293),controlPoint2:NSPoint(x:600,y:289))
        stem.line(to:NSPoint(x:665,y:214))
        stem.curve(to:NSPoint(x:440,y:357),controlPoint1:NSPoint(x:517,y:170),controlPoint2:NSPoint(x:440,y:233))
        stem.close();NSColor.white.setFill();stem.fill()
        NSGraphicsContext.restoreGraphicsState()
        let suffix=scale==2 ? "@2x":""
        try image.representation(using:.png,properties:[:])!.write(to:directory.appendingPathComponent("icon_\(points)x\(points)\(suffix).png"))
    }
}
