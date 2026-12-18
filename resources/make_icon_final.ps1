Add-Type -AssemblyName System.Drawing

function PF([double]$x, [double]$y) { return [System.Drawing.PointF]::new([float]$x, [float]$y) }
function RF([double]$x, [double]$y, [double]$w, [double]$h) { return [System.Drawing.RectangleF]::new([float]$x, [float]$y, [float]$w, [float]$h) }

function DrawWhole($g, [int]$S) {
    $beige  = [System.Drawing.Color]::FromArgb(255, 0xD9, 0xCB, 0xB4)
    $white  = [System.Drawing.Color]::FromArgb(255, 0xFB, 0xFB, 0xF6)
    $orange = [System.Drawing.Color]::FromArgb(255, 0xE0, 0x96, 0x4A)
    $gray   = [System.Drawing.Color]::FromArgb(255, 0x8C, 0x8C, 0x88)
    $black  = [System.Drawing.Color]::FromArgb(255, 0x33, 0x33, 0x33)
    $noseC  = [System.Drawing.Color]::FromArgb(255, 0xE5, 0x8B, 0x96)
    $maroon = [System.Drawing.Color]::FromArgb(255, 0x8B, 0x3B, 0x3B)
    $tongue = [System.Drawing.Color]::FromArgb(255, 0xE8, 0x7A, 0x86)
    $collar = [System.Drawing.Color]::FromArgb(255, 0xB2, 0x3A, 0x3A)
    $bell   = [System.Drawing.Color]::FromArgb(255, 0xF2, 0xC6, 0x3C)

    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear($beige)
    $k = $S / 512.0
    $g.ScaleTransform($k, $k)

    $wb = New-Object System.Drawing.SolidBrush($white)
    $ob = New-Object System.Drawing.SolidBrush($orange)
    $gb = New-Object System.Drawing.SolidBrush($gray)
    $eb = New-Object System.Drawing.SolidBrush($black)
    $nb = New-Object System.Drawing.SolidBrush($noseC)
    $mb = New-Object System.Drawing.SolidBrush($maroon)
    $tb = New-Object System.Drawing.SolidBrush($tongue)
    $cb = New-Object System.Drawing.SolidBrush($collar)
    $bb = New-Object System.Drawing.SolidBrush($bell)

    # 耳朵
    $earL = [System.Drawing.PointF[]]@( (PF 150 168), (PF 116 64), (PF 234 120) )
    $earR = [System.Drawing.PointF[]]@( (PF 362 168), (PF 396 64), (PF 278 120) )
    $g.FillPolygon($wb, $earL)
    $g.FillPolygon($wb, $earR)

    # 头（宽胖）
    $g.FillEllipse($wb, (RF 120 130 272 252))

    # 额头顶部对半分斑（左橙右灰）
    $g.FillPie($ob, [float]206, [float]130, [float]100, [float]100, [float]90, [float]180)
    $g.FillPie($gb, [float]206, [float]130, [float]100, [float]100, [float]270, [float]180)

    # 脸颊红色胡须点
    $g.FillEllipse($cb, (RF 150 236 22 6))
    $g.FillEllipse($cb, (RF 140 258 24 6))
    $g.FillEllipse($cb, (RF 150 280 22 6))
    $g.FillEllipse($cb, (RF 340 236 22 6))
    $g.FillEllipse($cb, (RF 348 258 24 6))
    $g.FillEllipse($cb, (RF 340 280 22 6))

    # 闭眼（斜的扁椭圆）
    $st = $g.Save(); $g.TranslateTransform(200, 232); $g.RotateTransform(18); $g.FillEllipse($eb, (RF -30 -7 60 14)); $g.Restore($st)
    $st = $g.Save(); $g.TranslateTransform(312, 232); $g.RotateTransform(-18); $g.FillEllipse($eb, (RF -30 -7 60 14)); $g.Restore($st)

    # 鼻子
    $g.FillEllipse($nb, (RF 246 268 20 14))

    # 张嘴 + 舌头
    $g.FillEllipse($mb, (RF 234 288 44 34))
    $g.FillEllipse($tb, (RF 244 302 24 16))

    # 项圈
    $g.FillEllipse($cb, (RF 148 350 216 28))

    # 铃铛
    $g.FillEllipse($bb, (RF 240 360 32 32))
    $g.FillEllipse($eb, (RF 253 370 6 6))

    $wb.Dispose(); $ob.Dispose(); $gb.Dispose(); $eb.Dispose(); $nb.Dispose(); $mb.Dispose(); $tb.Dispose(); $cb.Dispose(); $bb.Dispose()
}

$b512 = New-Object System.Drawing.Bitmap(512, 512)
$g = [System.Drawing.Graphics]::FromImage($b512)
DrawWhole $g 512
$g.Dispose()
$b512.Save('D:\gongzuo\ai\MudLog-ios\resources\preview.png', [System.Drawing.Imaging.ImageFormat]::Png)
$b512.Dispose()

$b96 = New-Object System.Drawing.Bitmap(96, 96)
$g = [System.Drawing.Graphics]::FromImage($b96)
DrawWhole $g 96
$g.Dispose()
$b96.Save('D:\gongzuo\ai\MudLog-ios\resources\preview_small.png', [System.Drawing.Imaging.ImageFormat]::Png)
$b96.Dispose()

Write-Output ("preview.png " + (Get-Item 'D:\gongzuo\ai\MudLog-ios\resources\preview.png').Length)
Write-Output "DONE"
