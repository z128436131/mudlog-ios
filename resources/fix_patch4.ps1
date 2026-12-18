Add-Type -AssemblyName System.Drawing

$cs = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
public static class PatchFix4 {
    static bool Orange(Color c){ return c.R > 210 && c.G > 100 && c.G < 190 && c.B < 95; }
    static bool Gray(Color c){ return Math.Abs(c.R-c.G) < 20 && Math.Abs(c.G-c.B) < 20 && c.R >= 130 && c.R <= 185; }
    static bool Black(Color c){ return c.R < 80 && c.G < 80 && c.B < 80; }
    public static string Fix(string inp, string outp){
        using (var bmp = new Bitmap(inp)) {
            int W = bmp.Width, H = bmp.Height;
            int yminD = int.MaxValue, ymaxD = -1;
            long divSum = 0; int divCnt = 0;
            for (int y = 0; y < H; y++) {
                bool seenOrange = false, hasGray = false;
                int blackX = -1;
                for (int x = 0; x < W; x++) {
                    Color c = bmp.GetPixel(x, y);
                    if (Orange(c)) { seenOrange = true; }
                    else if (Gray(c)) { hasGray = true; }
                    else if (Black(c) && seenOrange && !hasGray && blackX < 0) { blackX = x; }
                }
                if (seenOrange && hasGray && blackX > 0) {
                    divSum += blackX; divCnt++;
                    if (y < yminD) yminD = y; if (y > ymaxD) ymaxD = y;
                }
            }
            if (divCnt == 0) return "FAIL divCnt=0";
            int dx = (int)(divSum / divCnt);
            int barW = Math.Max(8, W / 82);
            using (var g = Graphics.FromImage(bmp)) {
                using (var br = new SolidBrush(Color.Black)) {
                    g.FillRectangle(br, dx - barW/2, yminD, barW, (ymaxD - yminD));
                }
            }
            bmp.Save(outp, ImageFormat.Png);
            return "divX=" + dx + " barW=" + barW + " divY=" + yminD + ".." + ymaxD + " rows=" + divCnt;
        }
    }
}
"@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing

$inp = 'D:\gongzuo\ai\MudLog-ios\resources\image-20261218-094534.png'
$outp = 'D:\gongzuo\ai\MudLog-ios\resources\icon-final.png'
$res = [PatchFix4]::Fix($inp, $outp)
Write-Output $res
if (Test-Path $outp) { Write-Output ("saved " + (Get-Item $outp).Length + " bytes") }
