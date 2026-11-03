$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$project = $PSScriptRoot
$eggsDir = (Resolve-Path (Join-Path $project '../../eggs')).Path
$names = @('ornitorenk', 'dragon', 'prex', 'trex', 'elephantbird', 'anka', 'ebabil')
$artboards = [System.Collections.Generic.List[string]]::new()
$assets = [System.Collections.Generic.List[string]]::new()

for ($i = 0; $i -lt $names.Count; $i++) {
    $name = $names[$i]
    $source = [System.Drawing.Image]::FromFile((Join-Path $eggsDir "$name.png"))
    try {
        $thumb = [System.Drawing.Bitmap]::new(240, 220)
        try {
            $graphics = [System.Drawing.Graphics]::FromImage($thumb)
            try {
                $graphics.Clear([System.Drawing.Color]::Transparent)
                $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
                $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $ratio = [Math]::Min(240 / $source.Width, 220 / $source.Height)
                $width = [int][Math]::Round($source.Width * $ratio)
                $height = [int][Math]::Round($source.Height * $ratio)
                $graphics.DrawImage($source, [System.Drawing.Rectangle]::new([int]((240 - $width) / 2), [int]((220 - $height) / 2), $width, $height))
            } finally { $graphics.Dispose() }
            $thumb.Save((Join-Path $project "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally { $thumb.Dispose() }
    } finally { $source.Dispose() }

    $assetId = 100 + $i
    $base = 1000 + $i * 10
    $artboards.Add(@"
  <Artboard defaultStateMachineId="0:$($base + 1)" width="240" height="220" name="$name" id="0:$base">
    <Image x="120" y="110" assetId="0:$assetId" name="Egg" id="0:$($base + 2)"/>
    <StateMachine name="Idle" id="0:$($base + 1)">
      <StateMachineLayer name="Motion" id="0:$($base + 3)">
        <AnyState x="200" y="-120"/>
        <ExitState x="400" y="-120"/>
        <EntryState><StateTransition stateToId="0:$($base + 4)"/></EntryState>
        <AnimationState x="200" animationId="0:$($base + 5)" id="0:$($base + 4)"/>
      </StateMachineLayer>
    </StateMachine>
    <LinearAnimation duration="45" name="Float" id="0:$($base + 5)">
      <KeyedObject objectId="0:$($base + 2)">
        <KeyedProperty propertyKey="14">
          <KeyFrameDouble value="110" frame="0" interpolationType="linear"/>
          <KeyFrameDouble value="104" frame="45" interpolationType="linear"/>
        </KeyedProperty>
      </KeyedObject>
    </LinearAnimation>
  </Artboard>
"@)
    $assets.Add("  <ImageAsset file=`"$name.png`" name=`"$name`" id=`"0:$assetId`"/>")
}

$rml = "<Rive version=`"1`" kind=`"fragment`">`n" + ($artboards -join "`n") + "`n" + ($assets -join "`n") + "`n</Rive>`n"
[System.IO.File]::WriteAllText((Join-Path $project 'scene.rml'), $rml, [System.Text.UTF8Encoding]::new($false))
