Add-Type -AssemblyName System.Drawing
$b = New-Object System.Drawing.Bitmap('D:\gongzuo\ai\MudLog-ios\resources\image-20261218-094534.png')
foreach ($y in 260,300,340,380,420,460) {
    $line = "y=$y : "
    foreach ($x in 360,400,440,480,500,512,524,540,560,600,640) {
        $c = $b.GetPixel($x, $y)
        $line += ("$x=[" + $c.R + "," + $c.G + "," + $c.B + "] ")
    }
    Write-Output $line
}
$b.Dispose()
