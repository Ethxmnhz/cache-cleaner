<#
.SYNOPSIS
    Cache Cleaner - find and remove cache and temp files that take up space on C:.
.DESCRIPTION
    A lightweight Windows utility (PowerShell + WinForms) that scans common cache,
    temp and log locations on the C: drive, shows how much space each one uses,
    and removes only what you select. Runs fully offline. No telemetry. No accounts.
    Logins, passwords and personal files are never touched.
.PARAMETER SelfTest
    Internal: builds the UI off-screen, scans, prints the results and exits.
.PARAMETER Shot
    Internal: with -SelfTest, saves a PNG render of the window to this path.
.PARAMETER AutoClean
    Headless: scans and cleans all items tagged Safe (no UI). Good for Task Scheduler.
.PARAMETER DryRun
    With -AutoClean: only prints what would be cleaned, deletes nothing.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File CacheCleaner.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File CacheCleaner.ps1 -AutoClean
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File CacheCleaner.ps1 -AutoClean -DryRun
.NOTES
    Author : Minhaz Shaikh
    LinkedIn: https://www.linkedin.com/in/minhazshaikh/
    GitHub  : https://github.com/ethxmnhz
    License : MIT
#>
param(
    [switch]$SelfTest,
    [string]$Shot,
    [switch]$AutoClean,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'

$script:AppName     = 'Cache Cleaner'
$script:AppVersion  = '1.0.0'
$script:Author      = 'Minhaz Shaikh'
$script:LinkedInUrl = 'https://www.linkedin.com/in/minhazshaikh/'
$script:GitHubUrl   = 'https://github.com/ethxmnhz'
$script:RepoUrl     = 'https://github.com/ethxmnhz/cache-cleaner'
$script:ExePath     = ''
try { $script:ExePath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName } catch { }
$script:Compiled    = ($script:ExePath -and ([IO.Path]::GetFileNameWithoutExtension($script:ExePath) -ne 'powershell'))
$script:ScriptDir   = if ($PSScriptRoot) { $PSScriptRoot } elseif ($script:ExePath) { Split-Path -Parent $script:ExePath } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$script:DataDir     = Join-Path $env:APPDATA 'CacheCleaner'
$script:SettingsPath = Join-Path $script:DataDir 'settings.json'
$script:HistoryPath  = Join-Path $script:DataDir 'history.log'
$script:UiReady     = $false
$script:IconBase64  = 'AAABAAEAQEAQAAAAAABoCgAAFgAAACgAAABAAAAAgAAAAAEABAAAAAAAAAoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAACAAAAAgIAAgAAAAIAAgACAgAAAgICAAMDAwAAAAP8AAP8AAAD//wD/AAAA/wD/AP//AAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAAAAAAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAAAAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmIAAAAAAAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmIAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAAACZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAABmZmZmZmZmZmZmZmf/+GZmZmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmZmZmj///hmZmZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmZmZmj////3ZmZmZmZmZmZmZmZmZmZgAABmZmZmZmZmZmZmj/////92ZmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmZmj///////ZmZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmZmj////////2ZmZmZmZmZmZmZmZmZgAABmZmZmZmZmZmj/////////hmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmj//////////4ZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmj/////+P////92ZmZmZmZmZmZmZmZgAABmZmZmZmZmj/////92//////dmZmZmZmZmZmZmZmAAAGZmZmZmZmj/////92Zv/////2ZmZmZmZmZmZmZmYAAAZmZmZmZmj/////92Zmf/////9mZmZmZmZmZmZmZgAABmZmZmZmf/////92ZmZn/////4ZmZmZmZmZmZmZmAAAGZmZmZmaP////92ZmZmaP////+GZmZmZmZmZmZmYAAAZmZmZmZv////92ZmZmZmj/////dmZmZmZmZmZmZgAABmZmZmZmj///92ZmZmZmZv/////3ZmZmZmZmZmZmAAAGZmZmZmZv//92ZmZmZmZmb/////9mZmZmZmZmZmYAAAZmZmZmZmaIhmZmZmZmZmZn/////4ZmZmZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZ/////+GZmZmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmj/////hmZmZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZo/////3ZmZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmb/////9mZmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZm//////ZmZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZ/////+GZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmZmj/////dmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZmZo/////2ZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZmaP////ZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmZmZm////hmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZv//92ZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmaIhmZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmYgAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZgAAAAJmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAAAAZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmIAAAAAAAAGZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmAAAAAAAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmZmZiAAAAAAAAAAAAAABmZmZmZmZmZmZmZmZmZmZmZmZmYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///////////////////////wAAAAAD///4AAAAAAD//+AAAAAAAD//wAAAAAAAH/+AAAAAAAAP/wAAAAAAAAf+AAAAAAAAA/4AAAAAAAAD/AAAAAAAAAH8AAAAAAAAAfwAAAAAAAAB+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD4AAAAAAAAAPgAAAAAAAAA+AAAAAAAAAD8AAAAAAAAAfwAAAAAAAAB/gAAAAAAAAH+AAAAAAAAA/8AAAAAAAAH/4AAAAAAAAf/gAAAAAAAD//gAAAAAAAf//AAAAAAAH///AAAAAAA////AAAAAAf/////////////////////////////////w=='

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$cs = @'
using System;
using System.IO;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public static class Native {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern uint GetDpiForSystem();
}

public static class FsTools {
    public static long DirSize(string root) {
        long total = 0;
        var stack = new Stack<string>();
        if (!Directory.Exists(root)) return 0;
        stack.Push(root);
        while (stack.Count > 0) {
            string d = stack.Pop();
            try {
                foreach (string f in Directory.EnumerateFiles(d)) {
                    try { total += new FileInfo(f).Length; } catch { }
                }
            } catch { }
            try {
                foreach (string sd in Directory.EnumerateDirectories(d)) {
                    try {
                        FileAttributes a = File.GetAttributes(sd);
                        if ((a & FileAttributes.ReparsePoint) != 0) continue;
                    } catch { continue; }
                    stack.Push(sd);
                }
            } catch { }
        }
        return total;
    }

    public static long[] CleanDir(string root, string[] skipNames) {
        long freed = 0; long skipped = 0;
        if (!Directory.Exists(root)) return new long[] { 0, 0 };
        var skip = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        if (skipNames != null) foreach (var s in skipNames) { if (!string.IsNullOrEmpty(s)) skip.Add(s); }
        CleanRec(root, skip, true, ref freed, ref skipped);
        return new long[] { freed, skipped };
    }

    static void CleanRec(string dir, HashSet<string> skip, bool isRoot, ref long freed, ref long skipped) {
        try {
            foreach (string f in Directory.EnumerateFiles(dir)) {
                try {
                    long len = new FileInfo(f).Length;
                    File.SetAttributes(f, FileAttributes.Normal);
                    File.Delete(f);
                    freed += len;
                } catch { skipped++; }
            }
        } catch { }
        try {
            foreach (string sub in Directory.EnumerateDirectories(dir)) {
                string name = Path.GetFileName(sub);
                if (isRoot && skip != null && skip.Contains(name)) continue;
                try {
                    FileAttributes a = File.GetAttributes(sub);
                    if ((a & FileAttributes.ReparsePoint) != 0) continue;
                } catch { continue; }
                CleanRec(sub, null, false, ref freed, ref skipped);
                try { Directory.Delete(sub, false); } catch { }
            }
        } catch { }
    }
}

public class RoundButton : Button {
    public int Radius = 8;
    public Color NormalBack = Color.White;
    public Color HoverBack = Color.FromArgb(241,239,234);
    public Color PressBack = Color.FromArgb(232,229,223);
    public Color BorderColor = Color.FromArgb(220,217,209);
    public Color TextColor = Color.FromArgb(29,35,33);
    bool hover, press;
    public RoundButton() {
        SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
        FlatStyle = FlatStyle.Flat; FlatAppearance.BorderSize = 0; BackColor = Color.Transparent; Cursor = Cursors.Hand;
        Font = new Font("Segoe UI Semibold", 9.5f);
        UseVisualStyleBackColor = false;
    }
    protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
    protected override void OnMouseLeave(EventArgs e) { hover = false; press = false; Invalidate(); base.OnMouseLeave(e); }
    protected override void OnMouseDown(MouseEventArgs e) { press = true; Invalidate(); base.OnMouseDown(e); }
    protected override void OnMouseUp(MouseEventArgs e) { press = false; Invalidate(); base.OnMouseUp(e); }
    protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
    protected override void OnPaint(PaintEventArgs e) {
        var g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
        Color bgp = Parent != null ? Parent.BackColor : Color.FromArgb(244,243,239);
        using (var bb = new SolidBrush(bgp)) g.FillRectangle(bb, ClientRectangle);
        RectangleF r = new RectangleF(0.5f, 0.5f, Width - 1f, Height - 1f);
        Color back = Enabled ? (press ? PressBack : (hover ? HoverBack : NormalBack)) : Color.FromArgb(236,234,229);
        Color tc = Enabled ? TextColor : Color.FromArgb(165,164,160);
        using (var path = Round(r, Radius)) {
            using (var b = new SolidBrush(back)) g.FillPath(b, path);
            if (BorderColor != Color.Transparent) using (var p = new Pen(BorderColor, 1f)) g.DrawPath(p, path);
        }
        TextRenderer.DrawText(g, Text, Font, ClientRectangle, tc, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
    }
    public static GraphicsPath Round(RectangleF r, int rad) {
        var p = new GraphicsPath();
        float d = rad * 2f;
        if (rad <= 0 || r.Width <= 0 || r.Height <= 0) { p.AddRectangle(r); return p; }
        p.AddArc(r.X, r.Y, d, d, 180, 90);
        p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
        p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
        p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
        p.CloseFigure();
        return p;
    }
}

public class RoundedPanel : Panel {
    public int Radius = 12;
    public Color FillColor = Color.White;
    public Color BorderColor = Color.FromArgb(229,226,219);
    public int BorderWidth = 1;
    public RoundedPanel() {
        SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
        BackColor = Color.Transparent;
    }
    protected override void OnPaint(PaintEventArgs e) {
        var g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
        Color bgp = Parent != null ? Parent.BackColor : Color.FromArgb(244,243,239);
        using (var bb = new SolidBrush(bgp)) g.FillRectangle(bb, ClientRectangle);
        using (var path = RoundButton.Round(new RectangleF(0.5f, 0.5f, Width - 1f, Height - 1f), Radius)) {
            using (var b = new SolidBrush(FillColor)) g.FillPath(b, path);
            if (BorderWidth > 0) using (var p = new Pen(BorderColor, BorderWidth)) g.DrawPath(p, path);
        }
    }
}

public class ItemRow : Control {
    public string ItemName = "";
    public string ItemDesc = "";
    public string SizeText = "0 B";
    public string TagText = "Safe";
    public Color TagBack = Color.Empty;
    public Color TagFore = Color.Empty;
    public bool Checked = false;
    public float S = 1f;
    public bool Hover = false;
    public Color Ink = Color.FromArgb(29,35,33);
    public Color Muted = Color.FromArgb(110,118,115);
    public Color Card = Color.White;
    public Color HoverBack = Color.FromArgb(247,250,249);
    public Color Accent = Color.FromArgb(14,124,102);
    public Color Line = Color.FromArgb(239,237,232);
    Font fName, fDesc, fSize, fTag;
    public ItemRow() {
        SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
        TabStop = false; Cursor = Cursors.Hand;
        fName = new Font("Segoe UI Semibold", 10f);
        fDesc = new Font("Segoe UI", 8.5f);
        fSize = new Font("Segoe UI Semibold", 10f);
        fTag = new Font("Segoe UI Semibold", 7.5f);
    }
    protected override void OnMouseEnter(EventArgs e) { Hover = true; Invalidate(); base.OnMouseEnter(e); }
    protected override void OnMouseLeave(EventArgs e) { Hover = false; Invalidate(); base.OnMouseLeave(e); }
    protected override void OnClick(EventArgs e) { Checked = !Checked; Invalidate(); base.OnClick(e); }
    protected override void OnPaint(PaintEventArgs e) {
        var g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
        Color bg = Hover ? HoverBack : Card;
        using (var b = new SolidBrush(bg)) g.FillRectangle(b, ClientRectangle);
        int pad = (int)Math.Round(18 * S);
        int box = (int)Math.Round(19 * S);
        int bx = pad; int by = (Height - box) / 2;
        var r = new RectangleF(bx + 0.5f, by + 0.5f, box - 1, box - 1);
        using (var path = RoundButton.Round(r, (int)Math.Round(5 * S))) {
            if (Checked) { using (var b = new SolidBrush(Accent)) g.FillPath(b, path); }
            else { using (var p = new Pen(Color.FromArgb(186,190,185), 1.5f)) g.DrawPath(p, path); }
        }
        if (Checked) {
            using (var p = new Pen(Color.White, (float)(2.0 * S))) {
                p.StartCap = LineCap.Round; p.EndCap = LineCap.Round; p.LineJoin = LineJoin.Round;
                var pts = new PointF[] { new PointF(bx + box * 0.26f, by + box * 0.53f), new PointF(bx + box * 0.44f, by + box * 0.71f), new PointF(bx + box * 0.76f, by + box * 0.31f) };
                g.DrawLines(p, pts);
            }
        }
        int textX = bx + box + (int)Math.Round(14 * S);
        Size tagSize = TextRenderer.MeasureText(g, TagText, fTag, new Size(200, 100), TextFormatFlags.NoPadding);
        int pillH = (int)Math.Round(22 * S);
        int pillW = tagSize.Width + (int)Math.Round(18 * S);
        int pillX = Width - pad - pillW;
        int pillY = (Height - pillH) / 2;
        using (var path = RoundButton.Round(new RectangleF(pillX, pillY, pillW, pillH), pillH / 2)) using (var b = new SolidBrush(TagBack)) g.FillPath(b, path);
        TextRenderer.DrawText(g, TagText, fTag, new Rectangle(pillX, pillY, pillW, pillH), TagFore, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);
        Size sz = TextRenderer.MeasureText(g, SizeText, fSize, new Size(300, 100), TextFormatFlags.NoPadding);
        int sizeX = pillX - (int)Math.Round(14 * S) - sz.Width;
        TextRenderer.DrawText(g, SizeText, fSize, new Rectangle(sizeX, 0, sz.Width, Height), Ink, TextFormatFlags.Right | TextFormatFlags.VerticalCenter | TextFormatFlags.NoPadding);
        int nameRight = sizeX - (int)Math.Round(16 * S);
        var nameRect = new Rectangle(textX, (int)Math.Round(9 * S), Math.Max(10, nameRight - textX), (int)Math.Round(24 * S));
        TextRenderer.DrawText(g, ItemName, fName, nameRect, Ink, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
        var descRect = new Rectangle(textX, (int)Math.Round(33 * S), Math.Max(10, nameRight - textX), (int)Math.Round(18 * S));
        TextRenderer.DrawText(g, ItemDesc, fDesc, descRect, Muted, TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix);
        using (var p = new Pen(Line, 1f)) g.DrawLine(p, textX, Height - 1, Width - pad, Height - 1);
    }
}
'@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Windows.Forms, System.Drawing, System.Core

[void][Native]::SetProcessDPIAware()
$script:Scale = [double][Native]::GetDpiForSystem() / 96.0
if ($script:Scale -le 0) { $script:Scale = 1.0 }

function S([double]$v) { return [int][math]::Round($v * $script:Scale) }

$Pal = @{
    Bg          = [Drawing.Color]::FromArgb(244, 243, 239)
    Card        = [Drawing.Color]::White
    Ink         = [Drawing.Color]::FromArgb(29, 35, 33)
    Muted       = [Drawing.Color]::FromArgb(110, 118, 115)
    Faint       = [Drawing.Color]::FromArgb(150, 156, 152)
    Border      = [Drawing.Color]::FromArgb(229, 226, 219)
    Line        = [Drawing.Color]::FromArgb(239, 237, 232)
    Hover       = [Drawing.Color]::FromArgb(247, 250, 249)
    Accent      = [Drawing.Color]::FromArgb(14, 124, 102)
    AccentHover = [Drawing.Color]::FromArgb(11, 106, 87)
    AccentPress = [Drawing.Color]::FromArgb(9, 92, 76)
    SafeBg      = [Drawing.Color]::FromArgb(228, 242, 236)
    SafeFg      = [Drawing.Color]::FromArgb(20, 102, 79)
    AdminBg     = [Drawing.Color]::FromArgb(251, 240, 217)
    AdminFg     = [Drawing.Color]::FromArgb(138, 90, 0)
    ReviewBg    = [Drawing.Color]::FromArgb(236, 239, 243)
    ReviewFg    = [Drawing.Color]::FromArgb(75, 90, 107)
}

function Fmt-Size([long]$b) {
    if ($b -ge 1GB) {
        $g = $b / 1GB
        if ($g -ge 100) { return ('{0:0} GB' -f $g) }
        return ('{0:0.0} GB' -f $g)
    }
    if ($b -ge 1MB) {
        $m = $b / 1MB
        if ($m -ge 10) { return ('{0:0} MB' -f $m) }
        return ('{0:0.0} MB' -f $m)
    }
    if ($b -ge 1KB) { return ('{0:0} KB' -f ($b / 1KB)) }
    if ($b -gt 0) { return "$b B" }
    return '0 B'
}

# ====================== Settings & history ======================
function Load-Settings {
    $s = @{ windowWidth = 0; windowHeight = 0; customFolders = @() }
    try {
        if (Test-Path -LiteralPath $script:SettingsPath) {
            $j = Get-Content -LiteralPath $script:SettingsPath -Raw | ConvertFrom-Json
            if ($j.windowWidth) { $s.windowWidth = [int]$j.windowWidth }
            if ($j.windowHeight) { $s.windowHeight = [int]$j.windowHeight }
            if ($j.customFolders) { $s.customFolders = @($j.customFolders) }
        }
    } catch { }
    return $s
}

function Save-Settings {
    try {
        if (-not (Test-Path -LiteralPath $script:DataDir)) { New-Item -ItemType Directory -Force -Path $script:DataDir | Out-Null }
        $custom = @()
        foreach ($it in $script:Items) { if ($it.Id -like 'custom-*' -and $it.Paths.Count -gt 0) { $custom += $it.Paths[0] } }
        $obj = [pscustomobject]@{
            windowWidth   = if ($form) { $form.ClientSize.Width } else { 0 }
            windowHeight  = if ($form) { $form.ClientSize.Height } else { 0 }
            customFolders = $custom
        }
        $obj | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $script:SettingsPath -Encoding UTF8
    } catch { }
}

function Write-History([long]$freed, [long]$skipped, [int]$items) {
    try {
        if (-not (Test-Path -LiteralPath $script:DataDir)) { New-Item -ItemType Directory -Force -Path $script:DataDir | Out-Null }
        $line = '{0}  freed={1}  skipped={2}  locations={3}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), (Fmt-Size $freed), $skipped, $items
        Add-Content -LiteralPath $script:HistoryPath -Value $line -Encoding UTF8
    } catch { }
}

# ====================== Scan targets ======================
function Get-BrowserCaches([string]$ud, [string[]]$shared) {
    $out = @()
    if (-not (Test-Path -LiteralPath $ud)) { return $out }
    $profs = @(Get-ChildItem -LiteralPath $ud -Force -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' })
    foreach ($p in $profs) {
        foreach ($c in @('Cache', 'Code Cache', 'GPUCache', 'Service Worker\CacheStorage', 'Service Worker\ScriptCache', 'DawnGraphiteCache', 'DawnWebGPUCache')) {
            $cp = Join-Path $p.FullName $c
            if (Test-Path -LiteralPath $cp) { $out += $cp }
        }
    }
    foreach ($c in $shared) {
        $cp = Join-Path $ud $c
        if (Test-Path -LiteralPath $cp) { $out += $cp }
    }
    return $out
}

function Get-CleanItems {
    $items = New-Object System.Collections.ArrayList
    function Add-Item([string]$id, [string]$cat, [string]$name, [string]$desc, [string]$tag, [bool]$default, [string]$kind, $paths, $exclude, [string]$pattern) {
        $existing = @()
        foreach ($p in @($paths)) { if ($p -and (Test-Path -LiteralPath $p)) { $existing += $p } }
        if ($kind -ne 'recycle' -and $existing.Count -eq 0) { return }
        if ($tag -eq 'Admin' -and $script:IsAdmin) { $tag = 'Safe'; $default = $true }
        [void]$items.Add([pscustomobject]@{ Id = $id; Category = $cat; Name = $name; Desc = $desc; Tag = $tag; Default = $default; Kind = $kind; Paths = $existing; Exclude = @($exclude); Pattern = $pattern; Size = [long]0; Checked = $default })
    }
    $L = $env:LOCALAPPDATA; $R = $env:APPDATA; $U = $env:USERPROFILE; $W = $env:SystemRoot

    # --- System & temp
    Add-Item 'utemp' 'System & temp' 'User temp files' 'Temporary files left by apps and installers (opencode assets excluded)' 'Safe' $true 'dir' @("$L\Temp") @('opencode') ''
    Add-Item 'recycle' 'System & temp' 'Recycle Bin' 'Deleted items still sitting in the Recycle Bin' 'Safe' $true 'recycle' @() @() ''
    Add-Item 'crash' 'System & temp' 'Crash dumps' 'Application crash dump files' 'Safe' $true 'dir' @("$L\CrashDumps") @() ''
    Add-Item 'd3d' 'System & temp' 'DirectX shader cache' 'Compiled GPU shaders - rebuilt automatically' 'Safe' $true 'dir' @("$L\D3DSCache") @() ''
    Add-Item 'nv' 'System & temp' 'NVIDIA shader cache' 'GPU shader caches - rebuilt automatically' 'Safe' $true 'dir' @("$L\NVIDIA\DXCache", "$L\NVIDIA\GLCache", "$L\NVIDIA Corporation\NV_Cache") @() ''
    Add-Item 'wintemp' 'System & temp' 'Windows temp folder' 'System-wide temporary files' 'Admin' $false 'dir' @("$W\Temp") @() ''
    Add-Item 'wu' 'System & temp' 'Windows Update cache' 'Downloaded update files waiting to install' 'Admin' $false 'dir' @("$W\SoftwareDistribution\Download") @() ''
    Add-Item 'thumbs' 'System & temp' 'Explorer thumbnail cache' 'Thumbnail and icon cache (files locked by Explorer are skipped)' 'Review' $false 'files' @("$L\Microsoft\Windows\Explorer") @() '*.db'

    # --- Developer caches
    Add-Item 'npm' 'Developer caches' 'npm cache' 'Downloaded npm packages - fetched again on install' 'Safe' $true 'dir' @("$L\npm-cache") @() ''
    Add-Item 'pip' 'Developer caches' 'pip cache' 'Python package cache' 'Safe' $true 'dir' @("$L\pip\Cache") @() ''
    Add-Item 'gradle' 'Developer caches' 'Gradle caches' 'Android/Gradle build caches - re-downloaded on next build' 'Safe' $true 'dir' @("$U\.gradle\caches") @() ''
    Add-Item 'gobuild' 'Developer caches' 'Go build cache' 'Compiled Go build artifacts' 'Safe' $true 'dir' @("$L\go-build") @() ''
    Add-Item 'nuget' 'Developer caches' 'NuGet package cache' 'Downloaded .NET packages' 'Safe' $true 'dir' @("$U\.nuget\packages") @() ''
    Add-Item 'vscode' 'Developer caches' 'VS Code caches and logs' 'Editor cache, GPU cache and logs' 'Safe' $true 'dir' @("$R\Code\Cache", "$R\Code\CachedData", "$R\Code\Code Cache", "$R\Code\GPUCache", "$R\Code\logs", "$R\Code\CachedProfilesData") @() ''
    Add-Item 'unity' 'Developer caches' 'Unity Hub download cache' 'Editor and module installers that are already installed' 'Safe' $true 'dir' @("$R\UnityHub\downloads") @() ''
    Add-Item 'codex' 'Developer caches' 'Codex runtimes' 'Re-downloaded automatically when needed' 'Safe' $true 'dir' @("$U\.cache\codex-runtimes") @() ''
    Add-Item 'dockerlog' 'Developer caches' 'Docker Desktop logs' 'Log files from Docker Desktop' 'Safe' $true 'dir' @("$L\Docker\log") @() ''
    Add-Item 'yarn' 'Developer caches' 'Yarn cache' 'Downloaded yarn packages' 'Safe' $true 'dir' @("$L\Yarn\Cache") @() ''
    Add-Item 'pnpm' 'Developer caches' 'pnpm store' 'Downloaded pnpm packages' 'Safe' $true 'dir' @("$L\pnpm\store") @() ''
    Add-Item 'playwright' 'Developer caches' 'Playwright browsers' 'Browser binaries for tests - re-downloaded on next run' 'Review' $false 'dir' @("$L\ms-playwright") @() ''

    # --- Browser caches
    $chromeUd = "$L\Google\Chrome\User Data"
    if (Test-Path -LiteralPath $chromeUd) {
        $cp = @(Get-BrowserCaches $chromeUd @('component_crx_cache', 'GrShaderCache', 'ShaderCache', 'GraphiteDawnCache', 'optimization_guide_model_store'))
        $nprof = @(Get-ChildItem -LiteralPath $chromeUd -Force -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' }).Count
        Add-Item 'chrome' 'Browser caches' 'Google Chrome cache' "Cached pages and code across $nprof profiles - logins and passwords untouched" 'Safe' $true 'dir' $cp @() ''
    }
    $edgeUd = "$L\Microsoft\Edge\User Data"
    if (Test-Path -LiteralPath $edgeUd) {
        $ep = @(Get-BrowserCaches $edgeUd @('GrShaderCache', 'ShaderCache', 'GraphiteDawnCache', 'component_crx_cache'))
        $nprof = @(Get-ChildItem -LiteralPath $edgeUd -Force -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' }).Count
        Add-Item 'edge' 'Browser caches' 'Microsoft Edge cache' "Cached pages and code across $nprof profiles - logins untouched" 'Safe' $true 'dir' $ep @() ''
    }
    $braveUd = "$L\BraveSoftware\Brave-Browser\User Data"
    if (Test-Path -LiteralPath $braveUd) {
        $bp = @(Get-BrowserCaches $braveUd @('GrShaderCache', 'ShaderCache'))
        Add-Item 'brave' 'Browser caches' 'Brave cache' 'Cached pages and code - logins untouched' 'Safe' $true 'dir' $bp @() ''
    }
    $ff = "$L\Mozilla\Firefox\Profiles"
    if (Test-Path -LiteralPath $ff) {
        $fp = @(Get-ChildItem -LiteralPath $ff -Force -Directory -ErrorAction SilentlyContinue | ForEach-Object { $c = Join-Path $_.FullName 'cache2'; if (Test-Path -LiteralPath $c) { $c } })
        Add-Item 'firefox' 'Browser caches' 'Firefox cache' 'Cached pages and images - logins untouched' 'Safe' $true 'dir' $fp @() ''
    }

    # --- App caches
    Add-Item 'discord' 'App caches' 'Discord cache' 'Cached images and code' 'Safe' $true 'dir' @("$R\discord\Cache", "$R\discord\Code Cache", "$R\discord\GPUCache") @() ''
    Add-Item 'slack' 'App caches' 'Slack cache' 'Cached files and code' 'Safe' $true 'dir' @("$R\Slack\Cache", "$R\Slack\Code Cache", "$R\Slack\GPUCache", "$R\Slack\Service Worker\CacheStorage") @() ''
    Add-Item 'spotify' 'App caches' 'Spotify cache' 'Cached audio and images' 'Safe' $true 'dir' @("$L\Spotify\Storage", "$R\Spotify\Cache") @() ''
    Add-Item 'postman' 'App caches' 'Postman cache' 'Cached responses and code' 'Safe' $true 'dir' @("$R\Postman\Cache", "$R\Postman\Code Cache", "$R\Postman\GPUCache") @() ''

    # --- Custom folders (user added)
    foreach ($cf in @($script:Settings.customFolders)) {
        if ($cf -and (Test-Path -LiteralPath $cf)) {
            $leaf = Split-Path $cf -Leaf
            if (-not $leaf) { $leaf = $cf }
            $cid = 'custom-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
            [void]$items.Add([pscustomobject]@{ Id = $cid; Category = 'Custom folders'; Name = $leaf; Desc = 'Custom folder - all of its contents are deleted when cleaned'; Tag = 'Review'; Default = $false; Kind = 'dir'; Paths = @($cf); Exclude = @(); Pattern = ''; Size = [long]0; Checked = $false })
        }
    }

    # --- Review first
    Add-Item 'oc' 'Review first' 'OpenCode temp (project assets)' 'Scratch files from OpenCode - may include Biker / Slime.io work in progress' 'Review' $false 'dir' @("$L\Temp\opencode") @() ''

    return $items
}

function Measure-Item($it) {
    $sum = [long]0
    switch ($it.Kind) {
        'dir' { foreach ($p in $it.Paths) { $sum += [FsTools]::DirSize($p) } }
        'files' {
            foreach ($p in $it.Paths) {
                foreach ($f in @(Get-ChildItem -LiteralPath $p -Filter $it.Pattern -File -Force -ErrorAction SilentlyContinue)) { $sum += [long]$f.Length }
            }
        }
        'recycle' {
            try {
                $sh = New-Object -ComObject Shell.Application
                $rb = $sh.NameSpace(10)
                foreach ($i in $rb.Items()) { $sum += [long]$i.Size }
            } catch { }
        }
    }
    return [long]$sum
}

function Invoke-Clean($sel, [switch]$NoDelete) {
    $freed = [long]0; $skipped = [long]0; $cleaned = 0
    foreach ($it in $sel) {
        if ($it.Tag -eq 'Admin' -and -not $script:IsAdmin) { continue }
        if ($script:UiReady) { $statusLeft.Text = "Cleaning - $($it.Name)"; [Windows.Forms.Application]::DoEvents() }
        if ($NoDelete) { $freed += [long]$it.Size; $cleaned++; continue }
        switch ($it.Kind) {
            'dir' {
                foreach ($p in $it.Paths) {
                    $r = [FsTools]::CleanDir($p, [string[]]$it.Exclude)
                    $freed += [long]$r[0]; $skipped += [long]$r[1]
                }
            }
            'files' {
                foreach ($p in $it.Paths) {
                    foreach ($f in @(Get-ChildItem -LiteralPath $p -Filter $it.Pattern -File -Force -ErrorAction SilentlyContinue)) {
                        try {
                            $len = [long]$f.Length
                            $f.Attributes = 'Normal'
                            Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
                            $freed += $len
                        } catch { $skipped++ }
                    }
                }
            }
            'recycle' {
                try { Clear-RecycleBin -Force -ErrorAction Stop } catch { }
                $freed += [long]$it.Size
            }
        }
        $it.Checked = $false
        $cleaned++
    }
    return @{ Freed = $freed; Skipped = $skipped; Cleaned = $cleaned }
}

# ====================== Data ======================
$script:Settings = Load-Settings
$script:IsAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$script:Items = @(Get-CleanItems)
$script:ItemById = @{}
foreach ($it in $script:Items) { $script:ItemById[$it.Id] = $it }
$script:Busy = $false
$script:TotalAll = [long]0
$script:RowOf = @{}
$script:FreeFrac = 0.5

function Out-Line([string]$t) {
    if ($script:Compiled) {
        # Compiled no-console exe: stdout would pop a message box, so write to a log file instead.
        try {
            if (-not (Test-Path -LiteralPath $script:DataDir)) { New-Item -ItemType Directory -Force -Path $script:DataDir | Out-Null }
            Add-Content -LiteralPath (Join-Path $script:DataDir 'autoclean.log') -Value ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $t) -Encoding UTF8
        } catch { }
    } else {
        Write-Output $t
    }
}

# ====================== Headless AutoClean ======================
if ($AutoClean) {
    foreach ($it in $script:Items) { $it.Size = [long](Measure-Item $it) }
    $sel = @($script:Items | Where-Object { $_.Tag -eq 'Safe' -and $_.Size -gt 0 })
    $total = [long]0; foreach ($it in $sel) { $total += $it.Size }
    if ($DryRun) {
        Out-Line "Cache Cleaner $($script:AppVersion) - AutoClean dry run (nothing deleted)"
        foreach ($it in $sel) { Out-Line ("{0,10}  {1}" -f (Fmt-Size $it.Size), $it.Name) }
        Out-Line "Would free $(Fmt-Size $total) across $($sel.Count) locations."
        exit 0
    }
    $res = Invoke-Clean $sel
    Write-History $res.Freed $res.Skipped $res.Cleaned
    Out-Line "Cache Cleaner $($script:AppVersion) - AutoClean: freed $(Fmt-Size $res.Freed), skipped $($res.Skipped) file(s), $($res.Cleaned) locations cleaned."
    exit 0
}

# ====================== UI ======================
[Windows.Forms.Application]::EnableVisualStyles()

$script:AppIcon = $null
$icoCandidates = @((Join-Path $script:ScriptDir 'CacheCleaner.ico'))
if ($script:ExePath) { $icoCandidates += (Join-Path (Split-Path -Parent $script:ExePath) 'CacheCleaner.ico') }
foreach ($icoPath in $icoCandidates) {
    if ($script:AppIcon) { break }
    if ($icoPath -and (Test-Path -LiteralPath $icoPath)) { try { $script:AppIcon = New-Object Drawing.Icon($icoPath) } catch { } }
}
if (-not $script:AppIcon -and $script:IconBase64 -and $script:IconBase64 -ne '__ICON' + '_BASE64__') {
    try {
        $iconBytes = [Convert]::FromBase64String($script:IconBase64)
        $iconStream = New-Object IO.MemoryStream(, $iconBytes)
        $script:AppIcon = New-Object Drawing.Icon($iconStream)
    } catch { }
}

$form = New-Object Windows.Forms.Form
$form.Text = "$($script:AppName) $($script:AppVersion)"
$startW = (S 1040); $startH = (S 730)
if ($script:Settings.windowWidth -ge (S 960) -and $script:Settings.windowHeight -ge (S 600)) { $startW = [int]$script:Settings.windowWidth; $startH = [int]$script:Settings.windowHeight }
$form.ClientSize = [Drawing.Size]::new($startW, $startH)
$form.MinimumSize = [Drawing.Size]::new((S 1000), (S 620))
$form.StartPosition = 'CenterScreen'
$form.BackColor = $Pal.Bg
$form.Font = New-Object Drawing.Font('Segoe UI', 9.5)
if ($script:AppIcon) { $form.Icon = $script:AppIcon } else { $form.Icon = [Drawing.SystemIcons]::Application }
$form.AutoScaleMode = [Windows.Forms.AutoScaleMode]::None

$script:Tip = New-Object Windows.Forms.ToolTip
$script:Tip.AutoPopDelay = 15000
$script:Tip.InitialDelay = 450
$script:Tip.ReshowDelay = 100
$script:Tip.ShowAlways = $true

# --- Header
$header = New-Object Windows.Forms.Panel
$header.BackColor = $Pal.Bg
$form.Controls.Add($header)

$logo = New-Object Windows.Forms.PictureBox
$logo.Size = [Drawing.Size]::new((S 46), (S 46))
$logo.Location = [Drawing.Point]::new((S 28), (S 20))
$logo.BackColor = $Pal.Bg
$logo.SizeMode = [Windows.Forms.PictureBoxSizeMode]::Zoom
if ($script:AppIcon) { $logo.Image = $script:AppIcon.ToBitmap() }
$header.Controls.Add($logo)

$title = New-Object Windows.Forms.Label
$title.Text = $script:AppName
$title.Font = New-Object Drawing.Font('Segoe UI Semibold', 20)
$title.ForeColor = $Pal.Ink
$title.AutoSize = $true
$title.Location = [Drawing.Point]::new((S 86), (S 15))
$header.Controls.Add($title)

$verLbl = New-Object Windows.Forms.Label
$verLbl.Text = "v$($script:AppVersion)"
$verLbl.Font = New-Object Drawing.Font('Segoe UI', 9)
$verLbl.ForeColor = $Pal.Faint
$verLbl.AutoSize = $true
$verLbl.Location = [Drawing.Point]::new((S 86) + $title.Width + (S 10), (S 31))
$header.Controls.Add($verLbl)

$sub = New-Object Windows.Forms.Label
$sub.Text = 'Caches and temp files on C: - pick what to remove. Files in use are skipped; logins are never touched.'
$sub.Font = New-Object Drawing.Font('Segoe UI', 9.5)
$sub.ForeColor = $Pal.Muted
$sub.AutoSize = $true
$sub.Location = [Drawing.Point]::new((S 88), (S 58))
$header.Controls.Add($sub)

$freeCard = New-Object RoundedPanel
$freeCard.Radius = (S 12); $freeCard.FillColor = $Pal.Card; $freeCard.BorderColor = $Pal.Border
$freeCard.BackColor = $Pal.Bg
$freeCard.Size = [Drawing.Size]::new((S 290), (S 76))
$header.Controls.Add($freeCard)

$freeCap = New-Object Windows.Forms.Label
$freeCap.Text = 'C: free space'
$freeCap.Font = New-Object Drawing.Font('Segoe UI', 8.5)
$freeCap.ForeColor = $Pal.Muted
$freeCap.BackColor = $Pal.Card
$freeCap.AutoSize = $true
$freeCap.Location = [Drawing.Point]::new((S 16), (S 10))
$freeCard.Controls.Add($freeCap)

$freeUsed = New-Object Windows.Forms.Label
$freeUsed.Text = ''
$freeUsed.Font = New-Object Drawing.Font('Segoe UI', 8.5)
$freeUsed.ForeColor = $Pal.Faint
$freeUsed.BackColor = $Pal.Card
$freeUsed.AutoSize = $false
$freeUsed.TextAlign = 'MiddleRight'
$freeUsed.Size = [Drawing.Size]::new((S 170), (S 20))
$freeUsed.Location = [Drawing.Point]::new($freeCard.Width - (S 16) - (S 170), (S 10))
$freeCard.Controls.Add($freeUsed)

$freeBig = New-Object Windows.Forms.Label
$freeBig.Text = '...'
$freeBig.Font = New-Object Drawing.Font('Segoe UI Semibold', 15)
$freeBig.ForeColor = $Pal.Ink
$freeBig.BackColor = $Pal.Card
$freeBig.AutoSize = $true
$freeBig.Location = [Drawing.Point]::new((S 16), (S 26))
$freeCard.Controls.Add($freeBig)

$freeCard.Add_Paint({
    param($s, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $x = S 16; $w = $s.Width - (S 32); $h = S 6
    $y = $s.Height - (S 17)
    $path = [RoundButton]::Round([Drawing.RectangleF]::new($x, $y, $w, $h), ($h / 2))
    $b = New-Object Drawing.SolidBrush($Pal.Line)
    $g.FillPath($b, $path); $b.Dispose(); $path.Dispose()
    $frac = [double]$script:FreeFrac
    if ($frac -lt 0.02) { $frac = 0.02 }
    if ($frac -gt 1) { $frac = 1 }
    $fw = [math]::Max([double]$h, [double]($w * $frac))
    $path2 = [RoundButton]::Round([Drawing.RectangleF]::new($x, $y, $fw, $h), ($h / 2))
    $b2 = New-Object Drawing.SolidBrush($Pal.Accent)
    $g.FillPath($b2, $path2); $b2.Dispose(); $path2.Dispose()
})

# --- Toolbar
$bar = New-Object Windows.Forms.Panel
$bar.BackColor = $Pal.Bg
$form.Controls.Add($bar)

function New-GhostButton([string]$text) {
    $b = New-Object RoundButton
    $b.Text = $text
    $b.Radius = S 8
    $b.Height = S 36
    $b.NormalBack = $Pal.Card
    $b.HoverBack = [Drawing.Color]::FromArgb(238, 236, 230)
    $b.PressBack = [Drawing.Color]::FromArgb(230, 227, 220)
    $b.BorderColor = [Drawing.Color]::FromArgb(220, 217, 209)
    $b.TextColor = $Pal.Ink
    $b.Width = [Windows.Forms.TextRenderer]::MeasureText($text, $b.Font).Width + (S 32)
    return $b
}

$btnSafe   = New-GhostButton 'Select safe'
$btnNone   = New-GhostButton 'Clear'
$btnScan   = New-GhostButton 'Rescan'
$btnAdd    = New-GhostButton 'Add folder'
$btnAdmin  = New-GhostButton 'Run as admin'
$btnAbout  = New-GhostButton 'About'
$btnExport = New-GhostButton 'Export CSV'
$bar.Controls.AddRange(@($btnSafe, $btnNone, $btnScan, $btnAdd, $btnAdmin, $btnAbout, $btnExport))

$btnClean = New-Object RoundButton
$btnClean.Text = 'Clean selected'
$btnClean.Radius = S 8
$btnClean.Height = S 36
$btnClean.Width = S 170
$btnClean.NormalBack = $Pal.Accent
$btnClean.HoverBack = $Pal.AccentHover
$btnClean.PressBack = $Pal.AccentPress
$btnClean.BorderColor = [Drawing.Color]::Transparent
$btnClean.TextColor = [Drawing.Color]::White
$bar.Controls.Add($btnClean)

# --- Status bar (with author links)
$status = New-Object Windows.Forms.Panel
$status.BackColor = $Pal.Bg
$form.Controls.Add($status)
$status.Add_Paint({
    param($s, $e)
    $p = New-Object Drawing.Pen($Pal.Border, 1)
    $e.Graphics.DrawLine($p, (S 28), 0, $s.Width - (S 28), 0)
    $p.Dispose()
})
$statusLeft = New-Object Windows.Forms.Label
$statusLeft.AutoSize = $false; $statusLeft.TextAlign = 'MiddleLeft'; $statusLeft.ForeColor = $Pal.Muted; $statusLeft.BackColor = $Pal.Bg
$statusLeft.Font = New-Object Drawing.Font('Segoe UI', 8.5)
$statusLeft.Text = 'Ready'
$status.Controls.Add($statusLeft)

$linkFont = New-Object Drawing.Font('Segoe UI Semibold', 8.5)
$madeBy = New-Object Windows.Forms.Label
$madeBy.Text = "Made by $($script:Author)"; $madeBy.AutoSize = $true; $madeBy.ForeColor = $Pal.Muted; $madeBy.BackColor = $Pal.Bg; $madeBy.Font = $linkFont
$status.Controls.Add($madeBy)
$linkLinkedIn = New-Object Windows.Forms.LinkLabel
$linkLinkedIn.Text = 'LinkedIn'; $linkLinkedIn.AutoSize = $true; $linkLinkedIn.LinkColor = $Pal.Accent; $linkLinkedIn.ActiveLinkColor = $Pal.AccentHover; $linkLinkedIn.VisitedLinkColor = $Pal.Accent; $linkLinkedIn.BackColor = $Pal.Bg; $linkLinkedIn.Font = $linkFont
$linkLinkedIn.LinkBehavior = 'HoverUnderline'
$linkLinkedIn.Add_LinkClicked({ try { Start-Process $script:LinkedInUrl } catch { } })
$status.Controls.Add($linkLinkedIn)
$linkGitHub = New-Object Windows.Forms.LinkLabel
$linkGitHub.Text = 'GitHub'; $linkGitHub.AutoSize = $true; $linkGitHub.LinkColor = $Pal.Accent; $linkGitHub.ActiveLinkColor = $Pal.AccentHover; $linkGitHub.VisitedLinkColor = $Pal.Accent; $linkGitHub.BackColor = $Pal.Bg; $linkGitHub.Font = $linkFont
$linkGitHub.LinkBehavior = 'HoverUnderline'
$linkGitHub.Add_LinkClicked({ try { Start-Process $script:GitHubUrl } catch { } })
$status.Controls.Add($linkGitHub)

# --- Scroll area
$scroll = New-Object Windows.Forms.Panel
$scroll.BackColor = $Pal.Bg
$scroll.AutoScroll = $true
$form.Controls.Add($scroll)

function Update-FreeSpace {
    try {
        $di = New-Object IO.DriveInfo('C')
        $free = [long]$di.AvailableFreeSpace
        $tot = [long]$di.TotalSize
        $used = $tot - $free
        $freeBig.Text = "$(Fmt-Size $free) free"
        $freeUsed.Text = "$(Fmt-Size $used) used of $(Fmt-Size $tot)"
        $script:FreeFrac = [double]$used / [double]$tot
        $freeCard.Invalidate()
    } catch { }
}

function Position-Toolbar {
    $x = S 28
    foreach ($b in @($btnSafe, $btnNone, $btnScan, $btnAdd)) { $b.Location = [Drawing.Point]::new($x, (S 6)); $x += $b.Width + (S 8) }
    $right = $bar.ClientSize.Width - (S 28)
    $btnClean.Left = $right - $btnClean.Width; $right = $btnClean.Left - (S 8)
    $btnExport.Left = $right - $btnExport.Width; $right = $btnExport.Left - (S 8)
    $btnAbout.Left = $right - $btnAbout.Width; $right = $btnAbout.Left - (S 8)
    if (-not $script:IsAdmin) { $btnAdmin.Left = $right - $btnAdmin.Width }
    foreach ($b in @($btnClean, $btnExport, $btnAbout, $btnAdmin)) { $b.Top = (S 6) }
}

function Update-Summary {
    $all = [long]0; $sel = [long]0; $n = 0
    foreach ($it in $script:Items) { $all += $it.Size; if ($it.Checked) { $sel += $it.Size; $n++ } }
    $script:TotalAll = $all
    if ($n -gt 0) { $txt = "Clean selected - $(Fmt-Size $sel)" } else { $txt = 'Clean selected' }
    $btnClean.Text = $txt
    $w = [Windows.Forms.TextRenderer]::MeasureText($txt, $btnClean.Font).Width + (S 44)
    $btnClean.Width = $w
    Position-Toolbar
    $btnClean.Enabled = ($n -gt 0) -and (-not $script:Busy)
    if (-not $script:Busy) {
        $statusLeft.Text = "$($script:Items.Count) locations - $(Fmt-Size $all) found - $(Fmt-Size $sel) selected"
    }
}

function Sync-Rows {
    foreach ($k in @($script:RowOf.Keys)) {
        $row = $script:RowOf[$k]
        if ($row -and $script:ItemById.ContainsKey($k)) {
            $row.Checked = [bool]$script:ItemById[$k].Checked
            $row.Invalidate()
        }
    }
    Update-Summary
}

function Remove-CustomItem([string]$id) {
    $script:Items = @($script:Items | Where-Object { $_.Id -ne $id })
    [void]$script:ItemById.Remove($id)
    Save-Settings
    Build-Cards
    Update-Summary
}

function Build-Cards {
    if ($script:Busy) { return }
    $scroll.SuspendLayout()
    $saved = [math]::Abs($scroll.AutoScrollPosition.Y)
    $scroll.Controls.Clear()
    $script:RowOf = @{}
    $catOrder = @('System & temp', 'Developer caches', 'Browser caches', 'App caches', 'Custom folders', 'Review first')
    $y = S 4
    $panelW = $scroll.ClientSize.Width
    if ($panelW -lt 400) { $panelW = (S 1040) - (S 40) }
    $cardW = $panelW - (S 48) - (S 22)
    if ($cardW -lt (S 400)) { $cardW = (S 400) }
    foreach ($cat in $catOrder) {
        $catItems = @($script:Items | Where-Object { $_.Category -eq $cat } | Sort-Object Size -Descending)
        if ($catItems.Count -eq 0) { continue }
        $rowH = S 64
        $cardH = (S 44) + ($catItems.Count * $rowH) + (S 8)
        $card = New-Object RoundedPanel
        $card.Radius = (S 12); $card.FillColor = $Pal.Card; $card.BorderColor = $Pal.Border; $card.BorderWidth = 1
        $card.BackColor = $Pal.Bg
        $card.Location = [Drawing.Point]::new((S 24), $y)
        $card.Size = [Drawing.Size]::new($cardW, $cardH)
        $lbl = New-Object Windows.Forms.Label
        $lbl.Text = $cat; $lbl.AutoSize = $true; $lbl.BackColor = $Pal.Card; $lbl.ForeColor = $Pal.Muted
        $lbl.Font = New-Object Drawing.Font('Segoe UI Semibold', 9)
        $lbl.Location = [Drawing.Point]::new((S 24), (S 14))
        $card.Controls.Add($lbl)
        $catTotal = [long]0
        foreach ($ci in $catItems) { $catTotal += $ci.Size }
        $tot = New-Object Windows.Forms.Label
        $tot.Text = "$(Fmt-Size $catTotal) in this group"
        $tot.AutoSize = $false; $tot.TextAlign = 'MiddleRight'; $tot.BackColor = $Pal.Card; $tot.ForeColor = $Pal.Faint
        $tot.Font = New-Object Drawing.Font('Segoe UI', 8.5)
        $tot.Location = [Drawing.Point]::new($cardW - (S 24) - (S 220), (S 13))
        $tot.Size = [Drawing.Size]::new((S 220), (S 24))
        $card.Controls.Add($tot)
        for ($i = 0; $i -lt $catItems.Count; $i++) {
            $it = $catItems[$i]
            $row = New-Object ItemRow
            $row.S = [float]$script:Scale
            $row.ItemName = $it.Name; $row.ItemDesc = $it.Desc; $row.SizeText = (Fmt-Size $it.Size)
            $row.TagText = $it.Tag; $row.Checked = [bool]$it.Checked
            switch ($it.Tag) {
                'Safe'  { $row.TagBack = $Pal.SafeBg;   $row.TagFore = $Pal.SafeFg }
                'Admin' { $row.TagBack = $Pal.AdminBg;  $row.TagFore = $Pal.AdminFg }
                default { $row.TagBack = $Pal.ReviewBg; $row.TagFore = $Pal.ReviewFg }
            }
            $row.Ink = $Pal.Ink; $row.Muted = $Pal.Muted; $row.Card = $Pal.Card; $row.HoverBack = $Pal.Hover; $row.Accent = $Pal.Accent; $row.Line = $Pal.Line
            $row.Location = [Drawing.Point]::new((S 6), (S 44) + ($i * $rowH))
            $row.Size = [Drawing.Size]::new($cardW - (S 12), $rowH)
            $row.Tag = $it
            $row.Add_Click({
                param($s, $e)
                $s.Tag.Checked = [bool]$s.Checked
                Update-Summary
            })
            $tipText = "$($it.Name)`n$($it.Paths -join "`n")"
            if ($it.Kind -eq 'recycle') { $tipText = "$($it.Name)`nEverything currently in the Recycle Bin" }
            if ($it.Id -like 'custom-*') { $tipText += "`nRight-click to remove this folder from the list" }
            $script:Tip.SetToolTip($row, $tipText)
            if ($it.Id -like 'custom-*') {
                $cms = New-Object Windows.Forms.ContextMenuStrip
                $mi = New-Object Windows.Forms.ToolStripMenuItem('Remove this folder from the list')
                $mi.Tag = $it.Id
                $mi.Add_Click({ param($s, $e) Remove-CustomItem ([string]$s.Tag) })
                [void]$cms.Items.Add($mi)
                $row.ContextMenuStrip = $cms
            }
            $card.Controls.Add($row)
            $script:RowOf[$it.Id] = $row
        }
        $scroll.Controls.Add($card)
        $y += $cardH + (S 14)
    }
    $scroll.AutoScrollMinSize = [Drawing.Size]::new(0, $y + (S 10))
    $scroll.ResumeLayout()
    $scroll.AutoScrollPosition = [Drawing.Point]::new(0, $saved)
}

function Start-Scan {
    $script:Busy = $true
    $btnScan.Enabled = $false; $btnSafe.Enabled = $false; $btnNone.Enabled = $false; $btnAdd.Enabled = $false; $btnClean.Enabled = $false
    $btnScan.Text = 'Scanning...'
    $n = $script:Items.Count
    for ($i = 0; $i -lt $n; $i++) {
        $it = $script:Items[$i]
        $statusLeft.Text = "Scanning $($i + 1) of $n - $($it.Name)"
        [Windows.Forms.Application]::DoEvents()
        $it.Size = [long](Measure-Item $it)
    }
    $script:Busy = $false
    $btnScan.Enabled = $true; $btnSafe.Enabled = $true; $btnNone.Enabled = $true; $btnAdd.Enabled = $true; $btnScan.Text = 'Rescan'
    Build-Cards
    Update-Summary
}

function Layout-All {
    $w = $form.ClientSize.Width; $h = $form.ClientSize.Height
    $header.Location = [Drawing.Point]::new(0, 0); $header.Size = [Drawing.Size]::new($w, (S 100))
    $freeCard.Location = [Drawing.Point]::new($w - $freeCard.Width - (S 28), (S 14))
    $bar.Location = [Drawing.Point]::new(0, (S 100)); $bar.Size = [Drawing.Size]::new($w, (S 52))
    Position-Toolbar
    $scroll.Location = [Drawing.Point]::new(0, (S 152)); $scroll.Size = [Drawing.Size]::new($w, $h - (S 152) - (S 42))
    $status.Location = [Drawing.Point]::new(0, $h - (S 42)); $status.Size = [Drawing.Size]::new($w, (S 42))
    $statusLeft.Location = [Drawing.Point]::new((S 30), 0); $statusLeft.Size = [Drawing.Size]::new([int]($w * 0.5), (S 42))
    $rx = $w - (S 30)
    $linkGitHub.Location = [Drawing.Point]::new($rx - $linkGitHub.Width, (S 12)); $rx = $linkGitHub.Left - (S 14)
    $linkLinkedIn.Location = [Drawing.Point]::new($rx - $linkLinkedIn.Width, (S 12)); $rx = $linkLinkedIn.Left - (S 14)
    $madeBy.Location = [Drawing.Point]::new($rx - $madeBy.Width, (S 12))
}

function Show-About {
    $d = New-Object Windows.Forms.Form
    $d.Text = "About $($script:AppName)"
    $d.ClientSize = [Drawing.Size]::new((S 500), (S 448))
    $d.StartPosition = 'CenterParent'
    $d.FormBorderStyle = 'FixedDialog'
    $d.MaximizeBox = $false; $d.MinimizeBox = $false
    $d.ShowInTaskbar = $false
    $d.BackColor = $Pal.Bg
    $d.Font = New-Object Drawing.Font('Segoe UI', 9.5)
    if ($script:AppIcon) { $d.Icon = $script:AppIcon }

    if ($script:AppIcon) {
        $pic = New-Object Windows.Forms.PictureBox
        $pic.Image = $script:AppIcon.ToBitmap()
        $pic.Size = [Drawing.Size]::new((S 58), (S 58))
        $pic.Location = [Drawing.Point]::new((S 28), (S 26))
        $pic.SizeMode = [Windows.Forms.PictureBoxSizeMode]::Zoom
        $pic.BackColor = $Pal.Bg
        $d.Controls.Add($pic)
    }
    $t = New-Object Windows.Forms.Label
    $t.Text = $script:AppName; $t.Font = New-Object Drawing.Font('Segoe UI Semibold', 18); $t.ForeColor = $Pal.Ink; $t.AutoSize = $true
    $t.Location = [Drawing.Point]::new((S 102), (S 24)); $d.Controls.Add($t)
    $v = New-Object Windows.Forms.Label
    $v.Text = "Version $($script:AppVersion)"; $v.Font = New-Object Drawing.Font('Segoe UI', 9); $v.ForeColor = $Pal.Muted; $v.AutoSize = $true
    $v.Location = [Drawing.Point]::new((S 104), (S 62)); $d.Controls.Add($v)

    $desc = New-Object Windows.Forms.Label
    $desc.Text = 'A lightweight Windows utility that finds cache and temp files taking up space on C: and removes only what you choose. Runs fully offline - no telemetry, no accounts - and it never touches saved logins or personal files.'
    $desc.Font = New-Object Drawing.Font('Segoe UI', 9.5); $desc.ForeColor = $Pal.Ink; $desc.BackColor = $Pal.Bg
    $desc.Location = [Drawing.Point]::new((S 28), (S 108)); $desc.Size = [Drawing.Size]::new((S 444), (S 70))
    $d.Controls.Add($desc)

    $made = New-Object Windows.Forms.Label
    $made.Text = "Made by $($script:Author)"; $made.Font = New-Object Drawing.Font('Segoe UI Semibold', 11.5); $made.ForeColor = $Pal.Ink; $made.AutoSize = $true
    $made.Location = [Drawing.Point]::new((S 28), (S 192)); $d.Controls.Add($made)

    $l1 = New-Object Windows.Forms.LinkLabel
    $l1.Text = 'linkedin.com/in/minhazshaikh'; $l1.Font = New-Object Drawing.Font('Segoe UI', 9.5); $l1.LinkColor = $Pal.Accent; $l1.ActiveLinkColor = $Pal.AccentHover; $l1.VisitedLinkColor = $Pal.Accent; $l1.BackColor = $Pal.Bg; $l1.AutoSize = $true
    $l1.Location = [Drawing.Point]::new((S 28), (S 226))
    $l1.Add_LinkClicked({ try { Start-Process $script:LinkedInUrl } catch { } })
    $d.Controls.Add($l1)

    $l2 = New-Object Windows.Forms.LinkLabel
    $l2.Text = 'github.com/ethxmnhz'; $l2.Font = New-Object Drawing.Font('Segoe UI', 9.5); $l2.LinkColor = $Pal.Accent; $l2.ActiveLinkColor = $Pal.AccentHover; $l2.VisitedLinkColor = $Pal.Accent; $l2.BackColor = $Pal.Bg; $l2.AutoSize = $true
    $l2.Location = [Drawing.Point]::new((S 28), (S 252))
    $l2.Add_LinkClicked({ try { Start-Process $script:GitHubUrl } catch { } })
    $d.Controls.Add($l2)

    $lic = New-Object Windows.Forms.Label
    $lic.Text = "MIT License  -  Copyright (c) 2026 $($script:Author)"; $lic.Font = New-Object Drawing.Font('Segoe UI', 8.5); $lic.ForeColor = $Pal.Faint; $lic.AutoSize = $true
    $lic.Location = [Drawing.Point]::new((S 28), (S 306)); $d.Controls.Add($lic)

    $repo = New-Object Windows.Forms.LinkLabel
    $repo.Text = 'Source code & releases: github.com/ethxmnhz/cache-cleaner'; $repo.Font = New-Object Drawing.Font('Segoe UI', 8.5); $repo.LinkColor = $Pal.Muted; $repo.ActiveLinkColor = $Pal.Accent; $repo.VisitedLinkColor = $Pal.Muted; $repo.BackColor = $Pal.Bg; $repo.AutoSize = $true
    $repo.Location = [Drawing.Point]::new((S 28), (S 330))
    $repo.Add_LinkClicked({ try { Start-Process $script:RepoUrl } catch { } })
    $d.Controls.Add($repo)

    $btnClose = New-Object RoundButton
    $btnClose.Text = 'Close'; $btnClose.Radius = (S 8); $btnClose.Size = [Drawing.Size]::new((S 110), (S 38))
    $btnClose.NormalBack = $Pal.Accent; $btnClose.HoverBack = $Pal.AccentHover; $btnClose.PressBack = $Pal.AccentPress
    $btnClose.BorderColor = [Drawing.Color]::Transparent; $btnClose.TextColor = [Drawing.Color]::White
    $btnClose.Location = [Drawing.Point]::new($d.ClientSize.Width - (S 28) - $btnClose.Width, $d.ClientSize.Height - (S 24) - $btnClose.Height)
    $btnClose.Add_Click({ param($s, $e) $s.FindForm().Close() })
    $d.Controls.Add($btnClose)
    $d.AcceptButton = $btnClose
    $d.CancelButton = $btnClose

    [void]$d.ShowDialog($form)
    $d.Dispose()
}

# --- Button actions
$btnSafe.Add_Click({
    foreach ($it in $script:Items) { $it.Checked = ($it.Tag -eq 'Safe') }
    Sync-Rows
})
$btnNone.Add_Click({
    foreach ($it in $script:Items) { $it.Checked = $false }
    Sync-Rows
})
$btnScan.Add_Click({ Start-Scan })
$btnAbout.Add_Click({ Show-About })
$btnAdmin.Add_Click({
    try {
        if ($script:Compiled) {
            Start-Process -FilePath $script:ExePath -Verb RunAs | Out-Null
        } else {
            Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`"" | Out-Null
        }
        $form.Close()
    } catch { }
})

$btnAdd.Add_Click({
    $dlg = New-Object Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Choose a folder to track. Its contents will be deleted when you clean it.'
    $dlg.ShowNewFolderButton = $false
    if ($dlg.ShowDialog($form) -ne [Windows.Forms.DialogResult]::OK) { return }
    $path = $dlg.SelectedPath
    if (-not $path) { return }
    $trim = $path.TrimEnd('\')
    if ($trim -eq ([IO.Path]::GetPathRoot($path)).TrimEnd('\')) {
        [Windows.Forms.MessageBox]::Show('Pick a folder, not an entire drive.', $script:AppName, 'OK', 'Warning') | Out-Null
        return
    }
    $blocked = @($env:SystemRoot, $env:USERPROFILE, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA, $env:APPDATA, $env:ProgramData)
    foreach ($b in $blocked) {
        if ($b -and ($trim -ieq $b.TrimEnd('\'))) {
            [Windows.Forms.MessageBox]::Show('That is a system or profile folder - choose a specific subfolder instead.', $script:AppName, 'OK', 'Warning') | Out-Null
            return
        }
    }
    foreach ($it in $script:Items) { if ($it.Paths -contains $path) { [Windows.Forms.MessageBox]::Show('That folder is already in the list.', $script:AppName, 'OK', 'Information') | Out-Null; return } }
    $leaf = Split-Path $path -Leaf; if (-not $leaf) { $leaf = $path }
    $it = [pscustomobject]@{ Id = ('custom-' + [guid]::NewGuid().ToString('N').Substring(0, 8)); Category = 'Custom folders'; Name = $leaf; Desc = 'Custom folder - all of its contents are deleted when cleaned'; Tag = 'Review'; Default = $false; Kind = 'dir'; Paths = @($path); Exclude = @(); Pattern = ''; Size = [long]0; Checked = $false }
    $script:Items += $it
    $script:ItemById[$it.Id] = $it
    $statusLeft.Text = "Measuring $leaf..."
    [Windows.Forms.Application]::DoEvents()
    $it.Size = [long](Measure-Item $it)
    Save-Settings
    Build-Cards
    Update-Summary
})

$btnExport.Add_Click({
    $sfd = New-Object Windows.Forms.SaveFileDialog
    $sfd.Title = 'Save scan report'
    $sfd.Filter = 'CSV file (*.csv)|*.csv'
    $sfd.FileName = "cache-cleaner-report-$(Get-Date -Format 'yyyyMMdd-HHmm').csv"
    try { $sfd.InitialDirectory = [Environment]::GetFolderPath('Desktop') } catch { }
    if ($sfd.ShowDialog($form) -ne [Windows.Forms.DialogResult]::OK) { return }
    try {
        $rows = foreach ($it in $script:Items) {
            [pscustomobject]@{
                Name      = $it.Name
                Category  = $it.Category
                Safety    = $it.Tag
                SizeBytes = $it.Size
                Size      = (Fmt-Size $it.Size)
                Selected  = $it.Checked
                Paths     = ($it.Paths -join '; ')
            }
        }
        $rows | Export-Csv -LiteralPath $sfd.FileName -NoTypeInformation -Encoding UTF8
        [Windows.Forms.MessageBox]::Show("Report saved to:`n$($sfd.FileName)", $script:AppName, 'OK', 'Information') | Out-Null
    } catch {
        [Windows.Forms.MessageBox]::Show("Could not save report:`n$($_.Exception.Message)", $script:AppName, 'OK', 'Warning') | Out-Null
    }
})

$btnClean.Add_Click({
    $sel = @($script:Items | Where-Object { $_.Checked })
    if ($sel.Count -eq 0) {
        [Windows.Forms.MessageBox]::Show('Select at least one location to clean.', $script:AppName, 'OK', 'Information') | Out-Null
        return
    }
    $total = [long]0; foreach ($it in $sel) { $total += $it.Size }
    $adminSel = @($sel | Where-Object { $_.Tag -eq 'Admin' })
    $msg = "Delete the contents of $($sel.Count) selected location(s) - about $(Fmt-Size $total)?`n`nFiles that are in use will be skipped. This cannot be undone."
    if ($adminSel.Count -gt 0 -and -not $script:IsAdmin) {
        $msg += "`n`nNote: $($adminSel.Count) item(s) need administrator rights and will be skipped. Use 'Run as admin' to clean those."
    }
    $ans = [Windows.Forms.MessageBox]::Show($msg, 'Confirm cleanup', 'YesNo', 'Question')
    if ($ans -ne [Windows.Forms.DialogResult]::Yes) { return }

    $script:Busy = $true
    $btnScan.Enabled = $false; $btnSafe.Enabled = $false; $btnNone.Enabled = $false; $btnAdd.Enabled = $false; $btnClean.Enabled = $false
    $res = Invoke-Clean $sel
    $script:Busy = $false
    Start-Scan
    Update-FreeSpace
    Write-History $res.Freed $res.Skipped $res.Cleaned
    $msg2 = "Freed $(Fmt-Size $res.Freed)."
    if ($res.Skipped -gt 0) { $msg2 += "`n$($res.Skipped) file(s) were in use and skipped." }
    if ($adminSel.Count -gt 0 -and -not $script:IsAdmin) { $msg2 += "`n$($adminSel.Count) admin-only item(s) were skipped." }
    [Windows.Forms.MessageBox]::Show($msg2, 'Cleanup complete', 'OK', 'Information') | Out-Null
    $statusLeft.Text = "Cleaned $(Fmt-Size $res.Freed) - $($script:Items.Count) locations still tracked"
})

$form.Add_Resize({
    if ($form.WindowState -eq 'Minimized') { return }
    $form.SuspendLayout()
    Layout-All
    Update-Summary
    Build-Cards
    $form.ResumeLayout()
})

$form.Add_FormClosing({
    try { Save-Settings } catch { }
})

# --- Initial state
$btnAdmin.Visible = -not $script:IsAdmin
Update-FreeSpace
Layout-All
Update-Summary
$script:UiReady = $true

if ($SelfTest) {
    $testLines = New-Object System.Collections.Generic.List[string]
    $form.StartPosition = 'Manual'
    $form.Location = [Drawing.Point]::new(-4000, -4000)
    $form.ShowInTaskbar = $false
    $form.Opacity = 0
    $form.Show()
    [Windows.Forms.Application]::DoEvents()
    Start-Scan
    [Windows.Forms.Application]::DoEvents()
    $testLines.Add("SelfTest OK - $($script:Items.Count) items, total $(Fmt-Size $script:TotalAll)")
    foreach ($it in @($script:Items | Sort-Object Size -Descending)) {
        $testLines.Add(("{0,10}  {1,-7} {2}" -f (Fmt-Size $it.Size), $it.Tag, $it.Name))
    }
    if ($Shot) {
        $bmp = New-Object Drawing.Bitmap($form.Width, $form.Height)
        $form.DrawToBitmap($bmp, [Drawing.Rectangle]::new(0, 0, $form.Width, $form.Height))
        $bmp.Save($Shot, [Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        $testLines.Add("Shot saved: $Shot")
        try { Set-Content -LiteralPath ([IO.Path]::ChangeExtension($Shot, '.log')) -Value $testLines -Encoding UTF8 } catch { }
    }
    if (-not $script:Compiled) { foreach ($ln in $testLines) { Write-Output $ln } }
    $form.Close()
    $form.Dispose()
    exit 0
}

[void]$form.ShowDialog()
