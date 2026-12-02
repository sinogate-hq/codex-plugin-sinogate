Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object Windows.Forms.Form
$form.Text = 'SinoGate API Key Setup'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object Drawing.Size(460, 140)
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.TopMost = $true

$label = New-Object Windows.Forms.Label
$label.Text = 'Paste your SinoGate API key (starts with sk-sg-):'
$label.Location = New-Object Drawing.Point(16, 16)
$label.AutoSize = $true

$inputBox = New-Object Windows.Forms.TextBox
$inputBox.Location = New-Object Drawing.Point(16, 44)
$inputBox.Width = 428
$inputBox.UseSystemPasswordChar = $true

$save = New-Object Windows.Forms.Button
$save.Text = 'Save'
$save.Location = New-Object Drawing.Point(364, 86)
$save.Width = 80
$save.Add_Click({
    $key = $inputBox.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($key)) {
        [void][Windows.Forms.MessageBox]::Show('Please paste your API key first.', 'SinoGate')
        return
    }
    if (-not $key.StartsWith('sk-sg-')) {
        $confirm = [Windows.Forms.MessageBox]::Show(
            'SinoGate API keys typically start with sk-sg-. Save this value anyway?',
            'SinoGate',
            [Windows.Forms.MessageBoxButtons]::YesNo,
            [Windows.Forms.MessageBoxIcon]::Warning
        )
        if ($confirm -ne [Windows.Forms.DialogResult]::Yes) {
            return
        }
    }
    try {
        [Environment]::SetEnvironmentVariable('SINOGATE_API_KEY', $key, 'User')
        if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable('SINOGATE_API_KEY', 'User'))) {
            throw 'Save failed.'
        }
        $inputBox.Clear()
        [void][Windows.Forms.MessageBox]::Show('Saved! Fully quit and restart Codex to continue.', 'SinoGate')
        $form.Close()
    } catch {
        [void][Windows.Forms.MessageBox]::Show('Could not write Windows user variable. Use cmd setx instead.', 'SinoGate')
    }
})

$form.Controls.AddRange(@($label, $inputBox, $save))
$form.AcceptButton = $save
$form.Add_Shown({ $inputBox.Focus() })
[void]$form.ShowDialog()