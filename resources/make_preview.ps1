Add-Type -AssemblyName System.Drawing

$W = 512
$teal   = [System.Drawing.Color]::FromArgb(255, 0x00, 0x69, 0x5C)
$white  = [System.Drawing.Color]::FromArgb(255, 0xFD, 0xFD, 0xFD)
$pink   = [System.Drawing.Color]::FromArgb(255, 0xF4, 0xA7, 0xB9)
$orange = [System.Drawing.Color]::FromArgb(255, 0xE0, 0x8A, 0x3C)
$dark   = [System.Drawing.Color]::FromArgb(255, 0x2E, 0x2E, 0x2E)
$outl   = [System.Drawing.Color]::FromArgb(255, 0xD6, 0xD6, 0xD6)
$whis   = [System.Drawing.Color]::FromArgb(255, 0x9A, 0x9A, 0x9A)

function PF([double]$x, [double]$y) { return [System.Drawing.PointF]::new([float]$x, [float]$y) }
function RF([double]$x, [double]$y, [double]$w, [double]$h) { return [System.Drawing.RectangleF]::new([float]$x, [float]$y, [float]$w, [float]$h) }

$bmp = New-Object System.Drawing.Bitmap($W, $W)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.Clear([System.Drawing.Color]::White)

# 圆角青绿背景
$r = 96
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(0, 0, $r, $r, 180, 90)
$path.AddArc($W - $r, 0, $r, $r, 270, 90)
$path.AddArc($W - $r, $W - $r, $r, $r, 0, 90)
$path.AddArc(0, $W - $r, $r, $r, 90, 90)
$path.CloseFigure()
$tb = New-Object System.Drawing.SolidBrush($teal)
$g.FillPath($tb, $path)

$wb = New-Object System.Drawing.SolidBrush($white)
$penOut = New-Object System.Drawing.Pen($outl, 4)
$penDark = New-Object System.Drawing.Pen($dark, 6)
$penWhis = New-Object System.Drawing.Pen($whis, 4)

# 尾巴（右侧弯曲）
$tailPen = New-Object System.Drawing.Pen($white, 34)
$tailPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$tailPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$tailPts = [System.Drawing.PointF[]]@( (PF 360 430), (PF 410 400), (PF 425 350), (PF 410 305) )
$g.DrawCurve($tailPen, $tailPts)

# 身体
$g.FillEllipse($wb, (RF 166 300 180 190))
$g.DrawEllipse($penOut, (RF 166 300 180 190))

# 前爪
$g.FillEllipse($wb, (RF 206 440 52 40))
$g.FillEllipse($wb, (RF 254 440 52 40))
$g.DrawEllipse($penOut, (RF 206 440 52 40))
$g.DrawEllipse($penOut, (RF 254 440 52 40))

# 耳朵（在头之前画）
$earL = [System.Drawing.PointF[]]@( (PF 150 116), (PF 118 20), (PF 214 74) )
$earR = [System.Drawing.PointF[]]@( (PF 362 116), (PF 394 20), (PF 298 74) )
$g.FillPolygon($wb, $earL)
$g.FillPolygon($wb, $earR)
$g.DrawPolygon($penOut, $earL)
$g.DrawPolygon($penOut, $earR)
$pb = New-Object System.Drawing.SolidBrush($pink)
$inL = [System.Drawing.PointF[]]@( (PF 152 104), (PF 132 46), (PF 196 82) )
$inR = [System.Drawing.PointF[]]@( (PF 360 104), (PF 380 46), (PF 316 82) )
$g.FillPolygon($pb, $inL)
$g.FillPolygon($pb, $inR)

# 头
$headRect = RF 144 93 224 224
$g.FillEllipse($wb, $headRect)
$g.DrawEllipse($penOut, $headRect)

# 三花斑（裁剪在头内）
$headPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$headPath.AddEllipse($headRect)
$g.SetClip($headPath)
$ob = New-Object System.Drawing.SolidBrush($orange)
$g.FillEllipse($ob, (RF 286 108 118 100))
$bb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 0x33, 0x33, 0x33))
$g.FillEllipse($bb, (RF 150 120 96 84))
$g.ResetClip()

# 眼睛
$eb = New-Object System.Drawing.SolidBrush($dark)
$g.FillEllipse($eb, (RF 194 176 44 56))
$g.FillEllipse($eb, (RF 274 176 44 56))
$hb = New-Object System.Drawing.SolidBrush($white)
$g.FillEllipse($hb, (RF 204 186 14 14))
$g.FillEllipse($hb, (RF 284 186 14 14))

# 鼻子
$nose = [System.Drawing.PointF[]]@( (PF 244 234), (PF 268 234), (PF 256 250) )
$g.FillPolygon($pb, $nose)

# 嘴
$g.DrawLine($penDark, (PF 256 250), (PF 256 260))
$g.DrawLine($penDark, (PF 256 260), (PF 242 272))
$g.DrawLine($penDark, (PF 256 260), (PF 270 272))

# 胡须
$g.DrawLine($penWhis, (PF 198 224), (PF 122 212))
$g.DrawLine($penWhis, (PF 198 242), (PF 116 248))
$g.DrawLine($penWhis, (PF 314 224), (PF 390 212))
$g.DrawLine($penWhis, (PF 314 242), (PF 396 248))

$g.Dispose()
$out = 'D:\gongzuo\ai\MudLog-ios\resources\preview.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output ("preview saved: " + $out + "  " + (Get-Item $out).Length + " bytes")
