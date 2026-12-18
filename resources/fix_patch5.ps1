Add-Type -AssemblyName System.Drawing

$cs = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
public static class PatchFix5 {
    static bool Orange(Color c){ return c.R > 210 && c.G > 100 && c.G < 190 && c.B < 95; }
    static bool Gray(Color c){ return Math.Abs(c.R-c.G) < 20 && Math.Abs(c.G-c.B) < 20 && c.R >= 130 && c.R <= 185; }
    static bool Black(Color c){ return c.R < 80 && c.G < 80 && c.B < 80; }
    public static string Fix(string inp, string outp){
        using (var bmp = new Bitmap(inp)) {
            int W = bmp.Width, H = bmp.Height;
            int Hlim = (int)(H * 0.55);
            int yminO = int.MaxValue, ymaxO = -1;
            long divSum = 0; int divCnt = 0;
            for (int y = 0; y < Hlim; y++) {
                bool seenOrange = false, hasGray = false;
                int blackX = -1;
                for (int x = 0; x < W; x++) {
                    Color c = bmp.GetPixel(x, y);
                    if (Orange(c)) { seenOrange = true; if (y<yminO)yminO=y; if (y>ymaxO)ymaxO=y; }
                    else if (Gray(c)) { hasGray = true; }
                    else if (Black(c) && seenOrange && !hasGray && blackX < 0) { blackX = x; }
                }
                if (seenOrange && hasGray && blackX > 0) { divSum += blackX; divCnt++; }
            }
            if (divCnt == 0 || ymaxO < 0) return "FAIL divCnt=" + divCnt + " yO=" + yminO + ".." + ymaxO;
            int dx = (int)(divSum / divCnt);
            int barW = Math.Max(8, W / 82);
            // 用橙色斑块的行高，但只取上半区，避免下方杂点
            int top = yminO;
            int bottom = ymaxO;
            using (var g = Graphics.FromImage(bmp)) {
                using (var br = new SolidBrush(Color.Black)) {
                    g.FillRectangle(br, dx - barW/2, top, barW, (bottom - top));
                }
            }
            bmp.Save(outp, ImageFormat.Png);
            return "divX=" + dx + " barW=" + barW + " orangeY=" + yminO + ".." + ymaxO + " divCnt=" + divCnt;
        }
    }
}
"@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing

$inp = 'D:\gongzuo\ai\MudLog-ios\resources\image-20261218-094534.png'
$outp = 'D:\gongzuo\ai\MudLog-ios\resources\icon-final.png'
$res = [PatchFix5]::Fix($inp, $outp)
Write-Output $res
if (Test-Path $outp) { Write-Output ("saved " + (Get-Item $outp).Length + " bytes") }
