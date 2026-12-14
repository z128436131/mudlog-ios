$enc = [System.Text.Encoding]::GetEncoding("GBK")
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append("window.GBK_ENCODE={")
$first = $true
for ($lead = 0x81; $lead -le 0xFE; $lead++) {
    for ($trail = 0x40; $trail -le 0xFE; $trail++) {
        if ($trail -eq 0x7F) { continue }
        $bytes = [byte[]]@([byte]$lead, [byte]$trail)
        $s = $enc.GetString($bytes)
        if ($s.Length -eq 1) {
            $cp = [int][char]$s
            if ($cp -ne 0xFFFD) {
                $code = ($lead * 256) + $trail
                if (-not $first) { [void]$sb.Append(",") }
                $first = $false
                [void]$sb.Append($cp).Append(":").Append($code)
            }
        }
    }
}
[void]$sb.Append("};")
$fn = "`nfunction gbkEncode(str){var out=[];for(var i=0;i<str.length;i++){var c=str.charCodeAt(i);if(c<128){out.push(c);}else{var code=window.GBK_ENCODE[c];if(code){out.push((code>>8)&255,code&255);}else{out.push(0x3F);}}}return out;}`n"
[void]$sb.Append($fn)

$out = 'D:\gongzuo\ai\MudLog-ios\www\gbk.js'
New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
[System.IO.File]::WriteAllText($out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Output ("gbk.js bytes = " + (Get-Item $out).Length)
