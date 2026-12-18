Add-Type -AssemblyName System.Drawing

$srcPath = 'D:\gongzuo\ai\MudLog-ios\resources\image-20261218-095136.png'
$root = 'D:\gongzuo\ai\MudLog\app\src\main\res'

$src = New-Object System.Drawing.Bitmap($srcPath)

function Resize-Save($img, [int]$size, [string]$path, [bool]$round) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    if ($round) {
        $p = New-Object System.Drawing.Drawing2D.GraphicsPath
        $p.AddEllipse(0, 0, $size, $size)
        $g.SetClip($p)
    }
    $g.DrawImage($img, 0, 0, $size, $size)
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

$dens = @{
    'mdpi'    = @(48, 108)
    'hdpi'    = @(72, 162)
    'xhdpi'   = @(96, 216)
    'xxhdpi'  = @(144, 324)
    'xxxhdpi' = @(192, 432)
}

foreach ($d in $dens.Keys) {
    $dir = Join-Path $root "mipmap-$d"
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $L = [int]$dens[$d][0]
    $F = [int]$dens[$d][1]
    Resize-Save $src $L (Join-Path $dir 'ic_launcher.png') $false
    Resize-Save $src $L (Join-Path $dir 'ic_launcher_round.png') $true
    Resize-Save $src $F (Join-Path $dir 'ic_launcher_foreground.png') $false
    Write-Output ("ok $d L=$L F=$F")
}

# 采样左上角颜色作为自适应背景色（前景满幅，背景基本被覆盖，仅兜底）
$c = $src.GetPixel(4, 4)
$hex = ('#{0:X2}{1:X2}{2:X2}' -f $c.R, $c.G, $c.B)
$xml = "<?xml version=`"1.0`" encoding=`"utf-8`"?>`n<resources>`n    <color name=`"ic_launcher_bg`">$hex</color>`n</resources>`n"
$bgPath = Join-Path $root 'values\ic_launcher_bg.xml'
[System.IO.File]::WriteAllText($bgPath, $xml, (New-Object System.Text.UTF8Encoding($false)))
Write-Output ("bg color $hex -> " + $bgPath)

$src.Dispose()
Write-Output 'DONE'
