Add-Type -AssemblyName System.Drawing

function PF([double]$x, [double]$y) { return [System.Drawing.PointF]::new([float]$x, [float]$y) }
function RF([double]$x, [double]$y, [double]$w, [double]$h) { return [System.Drawing.RectangleF]::new([float]$x, [float]$y, [float]$w, [float]$h) }

function DrawWhole($g, [int]$S) {
    $teal   = [System.Drawing.Color]::FromArgb(255, 0x00, 0x69, 0x5C)
    $white  = [System.Drawing.Color]::FromArgb(255, 0xFD, 0xFD, 0xFD)
    $pink   = [System.Drawing.Color]::FromArgb(255, 0xF4, 0xA7, 0xB9)
    $orange = [System.Drawing.Color]::FromArgb(255, 0xE0, 0x8A, 0x3C)
    $dark   = [System.Drawing.Color]::FromArgb(255, 0x2E, 0x2E, 0x2E)
    $whis   = [System.Drawing.Color]::FromArgb(255, 0xB0, 0xB0, 0xB0)

    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear($teal)

    # 缩放到 S（以 512 为基准）
    $k = $S / 512.0
    $g.ScaleTransform($k, $k)

    $wb = New-Object System.Drawing.SolidBrush($white)
    $pb = New-Object System.Drawing.SolidBrush($pink)

    # 耳朵
    $earL = [System.Drawing.PointF[]]@( (PF 150 150), (PF 118 40), (PF 220 96) )
    $earR = [System.Drawing.PointF[]]@( (PF 362 150), (PF 394 40), (PF 292 96) )
    $g.FillPolygon($wb, $earL)
    $g.FillPolygon($wb, $earR)
    $inL = [System.Drawing.PointF[]]@( (PF 158 138), (PF 138 66), (PF 206 100) )
    $inR = [System.Drawing.PointF[]]@( (PF 354 138), (PF 374 66), (PF 306 100) )
    $g.FillPolygon($pb, $inL)
    $g.FillPolygon($pb, $inR)

    # 头
    $g.FillEllipse($wb, (RF 148 120 216 216))

    # 三花斑（小块，留在头内）
    $ob = New-Object System.Drawing.SolidBrush($orange)
    $g.FillEllipse($ob, (RF 300 150 72 62))
    $bb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 0x33, 0x33, 0x33))
    $g.FillEllipse($bb, (RF 176 158 64 54))

    # 眼睛
    $eb = New-Object System.Drawing.SolidBrush($dark)
    $g.FillEllipse($eb, (RF 196 208 44 58))
    $g.FillEllipse($eb, (RF 272 208 44 58))
    $hb = New-Object System.Drawing.SolidBrush($white)
    $g.FillEllipse($hb, (RF 206 218 14 14))
    $g.FillEllipse($hb, (RF 282 218 14 14))

    # 鼻子
    $nose = [System.Drawing.PointF[]]@( (PF 244 276), (PF 268 276), (PF 256 292) )
    $g.FillPolygon($pb, $nose)

    # 嘴
    $pen = [System.Drawing.Pen]::new($dark, [float]6)
    $g.DrawLine($pen, (PF 256 292), (PF 256 302))
    $g.DrawLine($pen, (PF 256 302), (PF 242 314))
    $g.DrawLine($pen, (PF 256 302), (PF 270 314))

    # 胡须
    $wp = [System.Drawing.Pen]::new($whis, [float]4)
    $g.DrawLine($wp, (PF 196 258), (PF 118 248))
    $g.DrawLine($wp, (PF 196 276), (PF 114 286))
    $g.DrawLine($wp, (PF 316 258), (PF 394 248))
    $g.DrawLine($wp, (PF 316 276), (PF 398 286))

    $wb.Dispose(); $pb.Dispose(); $ob.Dispose(); $bb.Dispose(); $eb.Dispose(); $hb.Dispose(); $pen.Dispose(); $wp.Dispose()
}

# 512 预览
$b512 = New-Object System.Drawing.Bitmap(512, 512)
$g = [System.Drawing.Graphics]::FromImage($b512)
DrawWhole $g 512
$g.Dispose()
$b512.Save('D:\gongzuo\ai\MudLog-ios\resources\preview.png', [System.Drawing.Imaging.ImageFormat]::Png)
$b512.Dispose()

# 96 小图（模拟桌面图标大小）
$b96 = New-Object System.Drawing.Bitmap(96, 96)
$g = [System.Drawing.Graphics]::FromImage($b96)
DrawWhole $g 96
$g.Dispose()
$b96.Save('D:\gongzuo\ai\MudLog-ios\resources\preview_small.png', [System.Drawing.Imaging.ImageFormat]::Png)
$b96.Dispose()

Write-Output ("preview.png " + (Get-Item 'D:\gongzuo\ai\MudLog-ios\resources\preview.png').Length + " bytes")
Write-Output ("preview_small.png " + (Get-Item 'D:\gongzuo\ai\MudLog-ios\resources\preview_small.png').Length + " bytes")
