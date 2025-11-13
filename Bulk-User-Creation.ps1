# ==============================================
# Microsoft 365 Bulk User Creation & Licensing
# ==============================================

# Set paths
$csvPath = "C:\Users\<YourPath>\Users.csv"
$logPath = "C:\Users\<YourPath>\UserCreationLog.txt"

# Start logging
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $logPath -Value "`n============================================="
Add-Content -Path $logPath -Value "Run started at $timestamp"
Add-Content -Path $logPath -Value "============================================="

# Import users
if (!(Test-Path $csvPath)) {
    Write-Host "CSV file not found at $csvPath" -ForegroundColor Red
    exit
}
$users = Import-Csv $csvPath
Write-Host "Imported $($users.Count) users from CSV" -ForegroundColor Cyan

# Connect to Microsoft Graph
Connect-MgGraph -Scopes "User.ReadWrite.All","Directory.ReadWrite.All" | Out-Null
Write-Host "Connected to Microsoft Graph" -ForegroundColor Green

# Get Business Standard license
$sku = Get-MgSubscribedSku | Where-Object {$_.SkuPartNumber -eq "O365_BUSINESS_PREMIUM"}
if (-not $sku) {
    Write-Host "Could not find Microsoft 365 Business Standard license." -ForegroundColor Red
    exit
}
Write-Host "License found: $($sku.SkuPartNumber)" -ForegroundColor Green

# Function to generate random strong passwords
function New-RandomPassword {
    Add-Type -AssemblyName 'System.Web'
    return [System.Web.Security.Membership]::GeneratePassword(12, 2)
}

# Process each user
foreach ($user in $users) {
    Write-Host "`n---------------------------------------------" -ForegroundColor DarkGray
    Write-Host "Creating user: $($user.DisplayName)" -ForegroundColor Yellow

    $randomPassword = New-RandomPassword
    $passwordProfile = @{
        ForceChangePasswordNextSignIn = $true
        Password = $randomPassword
    }

    # Safely handle first/last names
    $firstName = if ($user.PSObject.Properties.Match('FirstName')) { $user.FirstName.Trim() } else { "" }
    $lastName  = if ($user.PSObject.Properties.Match('LastName'))  { $user.LastName.Trim() } else { "" }

    $userParams = @{
        AccountEnabled    = $true
        DisplayName       = $user.DisplayName.Trim()
        GivenName         = $firstName
        Surname           = $lastName
        MailNickname      = ($user.UserPrincipalName -split "@")[0]
        UserPrincipalName = $user.UserPrincipalName.Trim()
        JobTitle          = $user.JobTitle.Trim()
        Department        = $user.Department.Trim()
        UsageLocation     = $user.UsageLocation.Trim()
        PasswordProfile   = $passwordProfile
    }

    try {
        # Create user
        $newUser = New-MgUser @userParams
        Write-Host "User created: $($user.DisplayName)" -ForegroundColor Green

        # Assign license
        Set-MgUserLicense -UserId $newUser.Id -AddLicenses @{SkuId=$sku.SkuId} -RemoveLicenses @()
        Write-Host "License assigned: $($sku.SkuPartNumber)" -ForegroundColor Cyan

        # Log results
        $logEntry = "[$(Get-Date -Format 'HH:mm:ss')] Created: $($user.DisplayName) | UPN: $($user.UserPrincipalName) | Password: $randomPassword | License: $($sku.SkuPartNumber)"
        Add-Content -Path $logPath -Value $logEntry
    }
    catch {
        Write-Host "Error creating $($user.DisplayName): $_" -ForegroundColor Red
        Add-Content -Path $logPath -Value "[$(Get-Date -Format 'HH:mm:ss')] ERROR: $($user.DisplayName) - $_"
    }
}

Write-Host "`nAll users processed. Check the log file for details:" -ForegroundColor Cyan
Write-Host $logPath -ForegroundColor Yellow
Add-Content -Path $logPath -Value "Run completed at $(Get-Date)"
