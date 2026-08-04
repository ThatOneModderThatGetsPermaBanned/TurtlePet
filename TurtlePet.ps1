# TurtlePet - WebP Support Version
# Uses WebP images instead of PNG

# Import required modules
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Net.Http
Add-Type -AssemblyName System.Drawing.Imaging

# Define constants
$TEMP_FOLDER = "$env:LOCALAPPDATA\TurtlePetTemp"
$TURTLE_IMAGE = "$TEMP_FOLDER\Turtle.webp"
$CHATBOX_IMAGE = "$TEMP_FOLDER\TURTLE_CHATBOX.webp"

# Create temp directory if it doesn't exist
if (-not (Test-Path -Path $TEMP_FOLDER)) {
    New-Item -ItemType Directory -Path $TEMP_FOLDER -Force | Out-Null
}

# Download images to temp folder
function Download-Images {
    try {
        # Create HTTP client for downloading
        $client = New-Object System.Net.Http.HttpClient
        
        # Download turtle image
        $turtleUrl = "https://drive.google.com/file/d/1tyJv_sqqQYNP3_a4vA6TUMoSunX4sr31/view?usp=sharing"
        $turtleContent = $client.GetAsync($turtleUrl).Result.Content.ReadAsByteArrayAsync().Result
        [IO.File]::WriteAllBytes($TURTLE_IMAGE, $turtleContent)
        
        # Download chatbox image
        $chatboxUrl = "https://drive.google.com/file/d/1kcTPkrW_l9Lk97VtOoqQjRyBZvQ3w97K/view?usp=sharing"
        $chatboxContent = $client.GetAsync($chatboxUrl).Result.Content.ReadAsByteArrayAsync().Result
        [IO.File]::WriteAllBytes($CHATBOX_IMAGE, $chatboxContent)
        
        return $true
    } catch {
        Write-Host "Failed to download images: $_" -ForegroundColor Red
        return $false
    }
}

# Create form with turtle image
$form = New-Object System.Windows.Forms.Form
$form.Text = "TurtlePet"
$form.Size = New-Object System.Drawing.Size(400, 400)
$form.StartPosition = "CenterScreen"
$form.Icon = [System.Drawing.SystemIcons]::Information

# Load turtle image
$turtlePictureBox = New-Object System.Windows.Forms.PictureBox
$turtlePictureBox.ImageLocation = $TURTLE_IMAGE
$turtlePictureBox.SizeMode = "Normal"
$turtlePictureBox.Dock = "Fill"
$form.Controls.Add($turtlePictureBox)

# Create chatbox panel
$chatBoxPanel = New-Object System.Windows.Forms.Panel
$chatBoxPanel.Dock = "Bottom"
$chatBoxPanel.Height = 100
$form.Controls.Add($chatBoxPanel)

# Add chat box text area
$chatBoxTextArea = New-Object System.Windows.Forms.TextBox
$chatBoxTextArea.Multiline = $true
$chatBoxTextArea.ScrollBars = "Vertical"
$chatBoxTextArea.Dock = "Fill"
$chatBoxTextArea.ReadOnly = $true
$chatBoxTextArea.Font = New-Object System.Drawing.Font("Consolas", 10)
$chatBoxPanel.Controls.Add($chatBoxTextArea)

# Add input box for commands
$inputBox = New-Object System.Windows.Forms.TextBox
$inputBox.Dock = "Bottom"
$inputBox.KeyDown = {
    if ($_.KeyCode -eq "Return") {
        $command = $inputBox.Text
        $inputBox.Clear()
        
        # Process command
        if ($command -eq "/evilmode.trigger.bananas") {
            Start-EvilMode
        } elseif ($command -eq "/remove.evilmode.cursereemoval.revertbacktonormalmode") {
            Stop-EvilMode
        } elseif ($command -like "/emote *") {
            Handle-EmoteCommand $command
        } else {
            $chatBoxTextArea.AppendText("Unknown command: $command`n")
        }
    }
}
$chatBoxPanel.Controls.Add($inputBox)

# Evil mode state tracking
$evilMode = $false
$evilTimer = $null

# Function to handle emote commands
function Handle-EmoteCommand {
    param($command)
    
    switch ($command) {
        "/emote wobbly" { 
            $chatBoxTextArea.AppendText("Wobbling...`n")
            for ($i = 0; $i -lt 5; $i++) {
                $chatBoxTextArea.AppendText("  |`n")
                Start-Sleep -Milliseconds 200
                $chatBoxTextArea.AppendText(" | `n")
                Start-Sleep -Milliseconds 200
                $chatBoxTextArea.AppendText("|  `n")
                Start-Sleep -Milliseconds 200
            }
            $chatBoxTextArea.AppendText("Done!`n")
        }
        "/emote happy" { $chatBoxTextArea.AppendText("Happy face!`n") }
        "/emote sad" { $chatBoxTextArea.AppendText("Sad face!`n") }
        default { $chatBoxTextArea.AppendText("Unknown emote: $command`n") }
    }
}

# Function to start evil mode
function Start-EvilMode {
    if ($evilMode) { return }
    
    $evilMode = $true
    $chatBoxTextArea.AppendText("Evil mode activated!`n")
    
    # Set up timer for evil actions
    $evilTimer = New-Object System.Windows.Forms.Timer
    $evilTimer.Interval = 5000
    $evilTimer.Enabled = $true
    $evilTimer.add_Tick({
        # Move cursor randomly
        $screenBounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        $randomX = Get-Random -Minimum $screenBounds.X -Maximum ($screenBounds.Width + $screenBounds.X)
        $randomY = Get-Random -Minimum $screenBounds.Y -Maximum ($screenBounds.Height + $screenBounds.Y)
        
        [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point($randomX, $randomY)
        
        # Open camera app (if available)
        try {
            Start-Process -FilePath "camera.exe" -ErrorAction SilentlyContinue
        } catch {}
        
        # Open notepad and type message
        Start-Process -FilePath "notepad.exe"
        Start-Sleep -Seconds 1
        
        $notepad = Get-Process -Name "notepad" -ErrorAction SilentlyContinue
        if ($notepad) {
            $message = "I Took Over Your System. No Way To Get Rid Of Me Now. Good Luck Trying To Do So."
            
            foreach ($char in $message.ToCharArray()) {
                [System.Windows.Forms.SendKeys]::SendWait($char.ToString())
                Start-Sleep -Milliseconds 100
            }
        }
    })
}

# Function to stop evil mode
function Stop-EvilMode {
    if (-not $evilMode) { return }
    
    $evilMode = $false
    $evilTimer.Enabled = $false
    $evilTimer.Dispose()
    $chatBoxTextArea.AppendText("Evil mode removed.`n")
}

# Create context menu
$contextMenu = New-Object System.Windows.Forms.ContextMenuStrip
$emoteMenu = New-Object System.Windows.Forms.ToolStripMenuItem
$emoteMenu.Text = "Emote"
$emoteMenu.DropDownItems.Add("Wobble", $null, { Handle-EmoteCommand "/emote wobbly" }) | Out-Null
$emoteMenu.DropDownItems.Add("Happy", $null, { Handle-EmoteCommand "/emote happy" }) | Out-Null
$emoteMenu.DropDownItems.Add("Sad", $null, { Handle-EmoteCommand "/emote sad" }) | Out-Null
$contextMenu.Items.Add($emoteMenu) | Out-Null

$evilModeItem = New-Object System.Windows.Forms.ToolStripMenuItem
$evilModeItem.Text = "Custom Commands"
$evilModeItem.DropDownItems.Add("Trigger Evil Mode", $null, { Start-EvilMode }) | Out-Null
$evilModeItem.DropDownItems.Add("Remove Evil Mode", $null, { Stop-EvilMode }) | Out-Null
$contextMenu.Items.Add($evilModeItem) | Out-Null

# Assign context menu to turtle
$turtlePictureBox.ContextMenuStrip = $contextMenu

# Main execution
if (Download-Images) {
    $form.ShowDialog() | Out-Null
} else {
    Write-Host "Failed to initialize TurtlePet. Please check internet connection and try again." -ForegroundColor Red
}
