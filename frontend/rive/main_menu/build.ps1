$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$sourceDir = Join-Path $PSScriptRoot 'source'
$sprites = @('front_smile', 'front_wave', 'quarter_right', 'side_right', 'rear_quarter_right', 'back', 'walk_step_a', 'walk_step_b', 'front_blink', 'fly_wings_up')

foreach ($name in $sprites) {
    $source = [System.Drawing.Image]::FromFile((Join-Path $sourceDir "$name.png"))
    try {
        $bitmap = [System.Drawing.Bitmap]::new(140, 120)
        try {
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.Clear([System.Drawing.Color]::Transparent)
                $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
                $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $ratio = [Math]::Min(140 / $source.Width, 120 / $source.Height)
                $width = [int][Math]::Round($source.Width * $ratio)
                $height = [int][Math]::Round($source.Height * $ratio)
                $x = [int][Math]::Round((140 - $width) / 2)
                $y = [int][Math]::Round((120 - $height) / 2)
                $graphics.DrawImage($source, [System.Drawing.Rectangle]::new($x, $y, $width, $height))
            } finally { $graphics.Dispose() }
            $bitmap.Save((Join-Path $PSScriptRoot "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally { $bitmap.Dispose() }
    } finally { $source.Dispose() }
}

$source = [System.Drawing.Image]::FromFile((Join-Path $sourceDir 'egg_button.png'))
try {
    $bitmap = [System.Drawing.Bitmap]::new(249, 332)
    try {
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.Clear([System.Drawing.Color]::Transparent)
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.DrawImage($source, 0, 0, 249, 332)
        } finally { $graphics.Dispose() }
        $bitmap.Save((Join-Path $PSScriptRoot 'egg_button.png'), [System.Drawing.Imaging.ImageFormat]::Png)
    } finally { $bitmap.Dispose() }
} finally { $source.Dispose() }

$lines = [System.Collections.Generic.List[string]]::new()
function Add-Line([string]$line) { $lines.Add($line) }
$views = @(
    @{ name = 'FrontSmile'; asset = 201; mirror = $false },
    @{ name = 'FrontWave'; asset = 202; mirror = $false },
    @{ name = 'QuarterRight'; asset = 203; mirror = $false },
    @{ name = 'SideRight'; asset = 204; mirror = $false },
    @{ name = 'RearQuarterRight'; asset = 205; mirror = $false },
    @{ name = 'Back'; asset = 206; mirror = $false },
    @{ name = 'RearQuarterLeft'; asset = 205; mirror = $true },
    @{ name = 'SideLeft'; asset = 204; mirror = $true },
    @{ name = 'QuarterLeft'; asset = 203; mirror = $true },
    @{ name = 'WalkA'; asset = 207; mirror = $false },
    @{ name = 'WalkB'; asset = 208; mirror = $false },
    @{ name = 'FrontBlink'; asset = 209; mirror = $false },
    @{ name = 'FlyWingsUp'; asset = 210; mirror = $false }
)

function Add-Dragon([string]$name, [int]$nodeId, [int]$soloId, [int]$firstChildId, [int]$opacity) {
    Add-Line "    <Node x=`"125`" y=`"82`" opacity=`"$opacity`" name=`"$name`" id=`"0:$nodeId`">"
    Add-Line "      <Solo activeComponentId=`"0:$firstChildId`" name=`"$name Views`" id=`"0:$soloId`">"
    for ($i = 0; $i -lt $views.Count; $i++) {
        $view = $views[$i]
        $childId = $firstChildId + $i
        $mirror = if ($view.mirror) { ' scaleX="-1"' } else { '' }
        Add-Line "        <Image x=`"0`" y=`"0`" assetId=`"0:$($view.asset)`"$mirror name=`"$($view.name)`" id=`"0:$childId`"/>"
    }
    Add-Line '      </Solo>'
    Add-Line '    </Node>'
}

function Add-Property([int]$key, [array]$frames, [string]$type = 'Double') {
    Add-Line "        <KeyedProperty propertyKey=`"$key`">"
    foreach ($pair in $frames) {
        $interpolation = if ($type -eq 'Id') { '' } else { ' interpolationType="linear"' }
        Add-Line "          <KeyFrame$type value=`"$($pair[1])`" frame=`"$($pair[0])`"$interpolation/>"
    }
    Add-Line '        </KeyedProperty>'
}

$path = @(
    @(0,125,82), @(180,125,82), @(210,165,95), @(240,205,135),
    @(270,210,175), @(300,170,85), @(330,125,70), @(360,70,85),
    @(390,40,175), @(420,55,225), @(450,95,205), @(480,125,130), @(540,125,82)
)
$poses = @(
    @(0,0), @(12,1), @(24,0), @(36,2), @(50,3), @(64,4),
    @(80,5), @(96,6), @(112,7), @(128,8), @(144,0), @(160,1),
    @(180,0), @(210,2), @(240,3), @(270,4), @(300,5),
    @(330,6), @(360,7), @(390,8), @(420,0), @(450,1),
    @(465,0), @(480,1), @(495,0), @(540,0)
)
$scale = @(@(0,.95), @(180,.95), @(240,.72), @(330,.78), @(390,.72), @(450,.82), @(540,.95))

Add-Line '<Rive version="1" kind="fragment">'
Add-Line '  <Artboard defaultStateMachineId="0:50" width="249" height="432" styleId="0:2" name="PlayStage" id="0:1">'
Add-Line '    <LayoutComponentStyle name="Artboard Style" id="0:2"/>'
Add-Dragon 'FrontDragon' 10 11 20 1
Add-Line '    <Image x="124.5" y="266" assetId="0:200" name="EggAndPlayButton" id="0:40"/>'
Add-Dragon 'BackDragon' 100 101 110 0
Add-Line '    <StateMachine name="Dragon Orbit" id="0:50">'
Add-Line '      <StateMachineLayer name="Turn And Flight" id="0:51">'
Add-Line '        <AnyState x="200" y="-120"/>'
Add-Line '        <ExitState x="400" y="-120"/>'
Add-Line '        <EntryState><StateTransition stateToId="0:52"/></EntryState>'
Add-Line '        <AnimationState x="200" animationId="0:53" id="0:52"/>'
Add-Line '      </StateMachineLayer>'
Add-Line '    </StateMachine>'
Add-Line '    <LinearAnimation loopValue="loop" duration="540" name="Smile, Turn 360, Orbit, Wave" id="0:53">'

foreach ($dragon in @(@(10,11,20), @(100,101,110))) {
    Add-Line "      <KeyedObject objectId=`"0:$($dragon[0])`">"
    $xFrames = @($path | ForEach-Object { ,@($_[0], $_[1]) })
    $yFrames = @($path | ForEach-Object { ,@($_[0], $_[2]) })
    Add-Property 13 $xFrames
    Add-Property 14 $yFrames
    Add-Property 16 $scale
    Add-Property 17 $scale
    if ($dragon[0] -eq 10) {
        Add-Property 18 @(@(0,1), @(249,1), @(250,0), @(389,0), @(390,1), @(540,1))
    } else {
        Add-Property 18 @(@(0,0), @(249,0), @(250,1), @(389,1), @(390,0), @(540,0))
    }
    Add-Line '      </KeyedObject>'
    Add-Line "      <KeyedObject objectId=`"0:$($dragon[1])`">"
    $poseFrames = @($poses | ForEach-Object { ,@($_[0], "0:$($dragon[2] + $_[1])") })
    Add-Property 296 $poseFrames 'Id'
    Add-Line '      </KeyedObject>'
}

Add-Line '    </LinearAnimation>'
function Add-Motion([string]$name, [int]$id, [int]$duration, [string]$loop, [array]$points, [array]$pose, [array]$sizes, [array]$angles, [array]$frontAlpha, [array]$backAlpha) {
    Add-Line "    <LinearAnimation loopValue=`"$loop`" duration=`"$duration`" name=`"$name`" id=`"0:$id`">"
    foreach ($dragon in @(@(10,11,20,$frontAlpha), @(100,101,110,$backAlpha))) {
        Add-Line "      <KeyedObject objectId=`"0:$($dragon[0])`">"
        Add-Property 13 @($points | ForEach-Object { ,@($_[0], $_[1]) })
        Add-Property 14 @($points | ForEach-Object { ,@($_[0], $_[2]) })
        Add-Property 15 $angles
        Add-Property 16 $sizes
        Add-Property 17 $sizes
        Add-Property 18 $dragon[3]
        Add-Line '      </KeyedObject>'
        Add-Line "      <KeyedObject objectId=`"0:$($dragon[1])`">"
        Add-Property 296 @($pose | ForEach-Object { ,@($_[0], "0:$($dragon[2] + $_[1])") }) 'Id'
        Add-Line '      </KeyedObject>'
    }
    Add-Line '    </LinearAnimation>'
}

Add-Motion 'idle' 300 120 'loop' @(@(0,125,82),@(30,125,80),@(60,125,82),@(90,125,80),@(120,125,82)) @(@(0,0),@(38,11),@(44,0),@(120,0)) @(@(0,.95),@(30,.975),@(60,.95),@(90,.975),@(120,.95)) @(@(0,0),@(120,0)) @(@(0,1),@(120,1)) @(@(0,0),@(120,0))
Add-Motion 'walk' 301 90 'loop' @(@(0,75,92),@(22,100,89),@(45,125,92),@(67,150,89),@(90,175,92)) @(@(0,9),@(11,10),@(22,9),@(33,10),@(45,9),@(56,10),@(67,9),@(78,10),@(90,9)) @(@(0,.77),@(90,.77)) @(@(0,0),@(90,0)) @(@(0,1),@(90,1)) @(@(0,0),@(90,0))
Add-Motion 'climb' 302 120 'loop' @(@(0,42,188),@(20,58,148),@(40,83,117),@(60,125,100),@(80,167,117),@(100,192,148),@(120,208,188)) @(@(0,9),@(15,10),@(30,9),@(45,10),@(60,9),@(75,10),@(90,9),@(105,10),@(120,9)) @(@(0,.69),@(60,.73),@(120,.69)) @(@(0,-.6),@(30,-.28),@(60,0),@(90,.28),@(120,.6)) @(@(0,1),@(120,1)) @(@(0,0),@(120,0))
Add-Motion 'turn' 303 90 'loop' @(@(0,125,82),@(90,125,82)) @(@(0,0),@(10,2),@(20,3),@(30,4),@(40,5),@(50,6),@(60,7),@(70,8),@(80,0),@(90,0)) @(@(0,.95),@(90,.95)) @(@(0,0),@(90,0)) @(@(0,1),@(90,1)) @(@(0,0),@(90,0))
Add-Motion 'fly' 304 150 'loop' @(@(0,125,80),@(25,182,105),@(50,205,175),@(75,125,40),@(100,42,175),@(125,67,105),@(150,125,80)) @(@(0,12),@(12,0),@(24,12),@(36,0),@(48,12),@(60,0),@(72,12),@(84,0),@(96,12),@(108,0),@(120,12),@(132,0),@(150,12)) @(@(0,.83),@(50,.68),@(75,.78),@(100,.68),@(150,.83)) @(@(0,0),@(150,0)) @(@(0,1),@(45,1),@(46,0),@(104,0),@(105,1),@(150,1)) @(@(0,0),@(45,0),@(46,1),@(104,1),@(105,0),@(150,0))
Add-Motion 'celebrate' 305 90 'oneShot' @(@(0,125,82),@(15,125,44),@(30,125,82),@(45,125,55),@(60,125,82),@(90,125,82)) @(@(0,0),@(8,1),@(23,0),@(33,1),@(48,0),@(58,1),@(72,0),@(90,0)) @(@(0,.95),@(15,1.08),@(30,.95),@(45,1.04),@(60,.95),@(90,.95)) @(@(0,0),@(15,-.12),@(30,0),@(45,.12),@(60,0),@(90,0)) @(@(0,1),@(90,1)) @(@(0,0),@(90,0))
Add-Line '  </Artboard>'
Add-Line '  <ImageAsset file="egg_button.png" name="EggAndPlayButton" id="0:200"/>'
for ($i = 0; $i -lt $sprites.Count; $i++) {
    $assetId = 201 + $i
    Add-Line "  <ImageAsset file=`"$($sprites[$i]).png`" name=`"$($sprites[$i])`" id=`"0:$assetId`"/>"
}
Add-Line '</Rive>'
[System.IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'scene.rml'), $lines, [System.Text.UTF8Encoding]::new($false))
