import AppKit
let out = CommandLine.arguments[1]
for (n, px) in [("16x16",16),("16x16@2x",32),("32x32",32),("32x32@2x",64),("128x128",128),("128x128@2x",256),("256x256",256),("256x256@2x",512),("512x512",512),("512x512@2x",1024)] {
  let s = CGFloat(px)
  let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:px,pixelsHigh:px,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:rep)
  let r = NSRect(x:s*0.1,y:s*0.1,width:s*0.8,height:s*0.8)
  NSGradient(starting:NSColor(red:0.10,green:0.62,blue:0.52,alpha:1),ending:NSColor(red:0.05,green:0.38,blue:0.40,alpha:1))!.draw(in:NSBezierPath(roundedRect:r,xRadius:s*0.18,yRadius:s*0.18),angle:-90)
  let cfg = NSImage.SymbolConfiguration(pointSize:s*0.4,weight:.semibold).applying(.init(paletteColors:[.white]))
  let img = NSImage(systemSymbolName:"lock.open.fill",accessibilityDescription:nil)!.withSymbolConfiguration(cfg)!
  let k = s*0.46/max(img.size.width,img.size.height)
  let w = img.size.width*k, h = img.size.height*k
  img.draw(in:NSRect(x:(s-w)/2,y:(s-h)/2,width:w,height:h))
  NSGraphicsContext.restoreGraphicsState()
  try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"\(out)/icon_\(n).png"))
}
