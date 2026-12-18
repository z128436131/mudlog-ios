Add-Type -AssemblyName System.Drawing

$cs = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
public static class PatchFix {
    static bool IsOrange(Color c){
        return c.R > 190 && c.G > 105 && c.G < 205 && c.B < 135 && c.R > c.G && c.G > c.B;
    }
    static bool IsGray(Color c){
        return Math.Abs(c.R-c.G) < 26 && Math.Abs(c.G-c.B) < 26 && c.R > 90 && c.R < 185;
    }
    public static string Fix(string inp, string outp){
        using (var bmp = new Bitmap(inp)) {
            int W = bmp.Width, H = bmp.Height;
            int ymin = int.MaxValue, ymax = -1;
            long sum = 0; int cnt = 0;
            for (int y = 0; y < H; y++) {
                int bx = -1;
                for (int x = 1; x < W; x++) {
                    Color l = bmp.GetPixel(x-1, y);
                    Color r = bmp.GetPixel(x, y);
                    if (IsOrange(l) && IsGray(r)) { bx = x; break; }
                }
                if (bx > 0) { sum += bx; cnt++; if (y < ymin) ymin = y; if (y > ymax) ymax = y; }
            }
            if (cnt == 0) return "NO_BOUNDARY";
            int boundaryX = (int)(sum / cnt);
            int lineW = Math.Max(6, W / 130);
            using (var g = Graphics.FromImage(bmp)) {
                using (var br = new SolidBrush(Color.Black)) {
                    g.FillRectangle(br, boundaryX - lineW/2, ymin, lineW, (ymax - ymin));
                }
            }
            bmp.Save(outp, ImageFormat.Png);
            return "boundaryX=" + boundaryX + " y=" + ymin + ".." + ymax + " rows=" + cnt;
        }
    }
}
"@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing

$inp = 'D:\gongzuo\ai\MudLog-ios\resources\image-20261218-094534.png'
$outp = 'D:\gongzuo\ai\MudLog-ios\resources\icon-final.png'
$res = [PatchFix]::Fix($inp, $outp)
Write-Output $res
if (Test-Path $outp) { Write-Output ("saved " + (Get-Item $outp).Length + " bytes") }
