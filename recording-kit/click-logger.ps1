# Data Expert - click logger for lesson recordings (Windows).
# Writes WHEN and WHERE the mouse clicks and moves, so the video edit can zoom to the right place.
# It records that a key was pressed, never WHICH key (no passwords or text are stored).
#
# Start: double-click start-click-logger.bat (or: powershell -ExecutionPolicy Bypass -File click-logger.ps1)
# Stop:  click this window and press Q, or simply close the window. Everything is saved as it happens.

$ErrorActionPreference = "Stop"

$source = @'
using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class DataExpertClickLogger
{
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern short GetAsyncKeyState(int vKey);
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int index);
    [StructLayout(LayoutKind.Sequential)] struct POINT { public int X; public int Y; }
    [DllImport("user32.dll")] static extern bool GetCursorPos(out POINT p);

    static bool Down(int vKey) { return (GetAsyncKeyState(vKey) & 0x8000) != 0; }

    static bool StopRequested()
    {
        try
        {
            while (Console.KeyAvailable)
            {
                ConsoleKeyInfo k = Console.ReadKey(true);
                if (k.Key == ConsoleKey.Q) return true;
            }
        }
        catch (InvalidOperationException) { }
        return false;
    }

    public static int Run(string path)
    {
        // Real screen pixels even when Windows display scaling is 125% or 150%.
        SetProcessDPIAware();
        long t0 = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds();
        Stopwatch clock = Stopwatch.StartNew();
        int lines = 0;

        using (StreamWriter w = new StreamWriter(path, false, new UTF8Encoding(false)))
        {
            w.AutoFlush = true;
            w.WriteLine("time_ms,event,x,y");
            // Primary screen size, for matching mouse positions to the recorded screen.
            w.WriteLine("{0},screen,{1},{2}", t0, GetSystemMetrics(0), GetSystemMetrics(1));

            bool left = false, right = false;
            int lastX = int.MinValue, lastY = int.MinValue;
            long lastMove = 0, lastKey = 0, lastStatus = 0;

            while (true)
            {
                long now = t0 + clock.ElapsedMilliseconds;
                POINT p;
                GetCursorPos(out p);

                bool l = Down(0x01), r = Down(0x02);
                if (l && !left) { w.WriteLine("{0},left_down,{1},{2}", now, p.X, p.Y); lines++; }
                if (!l && left) { w.WriteLine("{0},left_up,{1},{2}", now, p.X, p.Y); lines++; }
                if (r && !right) { w.WriteLine("{0},right_down,{1},{2}", now, p.X, p.Y); lines++; }
                left = l; right = r;

                if ((p.X != lastX || p.Y != lastY) && now - lastMove >= 100)
                {
                    w.WriteLine("{0},move,{1},{2}", now, p.X, p.Y);
                    lastX = p.X; lastY = p.Y; lastMove = now; lines++;
                }

                // Typing activity only: which key it was is never looked at or stored.
                if (now - lastKey >= 250)
                {
                    for (int k = 0x08; k <= 0xFE; k++)
                    {
                        if (Down(k)) { w.WriteLine("{0},key,{1},{2}", now, p.X, p.Y); lastKey = now; lines++; break; }
                    }
                }

                if (now - lastStatus >= 5000)
                {
                    Console.Write("\r  Yozilmoqda: {0} daqiqa {1:00} soniya, {2} ta qator   ", (now - t0) / 60000, (now - t0) / 1000 % 60, lines);
                    lastStatus = now;
                }
                if (StopRequested()) break;
                Thread.Sleep(15);
            }
        }
        return lines;
    }
}
'@

Add-Type -TypeDefinition $source -Language CSharp

$folder = Join-Path $PSScriptRoot "loglar"
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$file = Join-Path $folder ("clicks_" + (Get-Date -Format "yyyy-MM-dd_HH-mm-ss") + ".csv")

Write-Host ""
Write-Host "  Click logger ishlayapti." -ForegroundColor Green
Write-Host "  Fayl: $file"
Write-Host "  1) Endi OBS'da yozishni boshlang.  2) Tugagach OBS'ni to'xtating."
Write-Host "  3) Keyin shu oynani bosib Q tugmasini bosing (yoki oynani yoping)."
Write-Host ""

$count = [DataExpertClickLogger]::Run($file)
Write-Host ""
Write-Host "  Tayyor: $count ta qator saqlandi -> $file" -ForegroundColor Green
