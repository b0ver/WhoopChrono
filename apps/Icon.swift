import AppKit
let ctx=CGContext(data:nil,width:1024,height:1024,bitsPerComponent:8,bytesPerRow:4096,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.setFillColor(red:0.06,green:0.09,blue:0.13,alpha:1)
ctx.fill(CGRect(x:0,y:0,width:1024,height:1024))
ctx.setStrokeColor(red:0.78,green:0.98,blue:0.38,alpha:1)
ctx.setLineWidth(76)
ctx.setLineCap(.round)
ctx.addArc(center:CGPoint(x:512,y:490),radius:303,startAngle:0.67,endAngle:0.06,clockwise:false)
ctx.strokePath()
ctx.move(to:CGPoint(x:454,y:890));ctx.addLine(to:CGPoint(x:570,y:890));ctx.strokePath()
ctx.setStrokeColor(red:0.4,green:0.8,blue:1,alpha:1)
ctx.move(to:CGPoint(x:512,y:490));ctx.addLine(to:CGPoint(x:830,y:625));ctx.strokePath()
let rep=NSBitmapImageRep(cgImage:ctx.makeImage()!)
try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"Icon.png"))
