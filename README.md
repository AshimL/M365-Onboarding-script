# Microsoft 365 Bulk User Creation & Licensing

This PowerShell script automates the **onboarding of Microsoft 365 users**. It reads a CSV file containing user details, creates users in Microsoft 365, 
generates strong random passwords, enforces password change at first login, assigns a Microsoft 365 Business Standard license, and logs the results.
It is designed for bulk user creation, saving time for IT teams during onboarding.

## Features

- Bulk creation of Microsoft 365 users from a CSV file.
- Automatic generation of strong passwords.
- Forces users to change their password on first login.
- Assigns Microsoft 365 Business Standard licenses automatically.
- Logs all actions in a text file for auditing.

## Prerequisites and Setup

1. Install **Microsoft Graph PowerShell SDK** (required to connect to Microsoft 365 and manage users):
   ```powershell
   - Install-Module Microsoft.Graph -Scope CurrentUser
   
2. Prepare a CSV file with user details. Example:
  -  DisplayName,UserPrincipalName,FirstName,LastName,JobTitle,Department,UsageLocation
  -  User One,userone@yourdomain.com,User,One,Marketing Manager,Marketing,AU

3. Clone or download this repository to your computer and place your CSV file in an easily accessible folder.
4. Open the script Bulk-User-Creation.ps1 and update the paths to your CSV and log file:
   - $csvPath = "C:\Your\Path\To\Users.csv"
   - $logPath = "C:\Your\Path\To\UserCreationLog.txt"
5. Open PowerShell as Administrator.

## Running the Script
1. Navigate to the folder containing the script:
   cd "C:\Your\Path\To\Script\Folder"
2. Then execute:
   .\Bulk-User-Creation.ps1

A Microsoft 365 login popup will appear. Sign in with an admin account that has permission to create users and assign licenses. 
The script will automatically read your CSV file, create users, assign licenses, enforce password change at first login, and log all actions to the log file you specified.

## Notes and Best Practices
- Ensure your Microsoft 365 admin account has sufficient privileges.
- Always test with dummy accounts before running on production users.
- The script safely handles missing first or last names.
- Log files include passwords generated for new users, handle securely.
- This tool is ideal for onboarding multiple users efficiently and consistently.

## License
This project is open-source and free to use for educational or demonstration purposes.
   

   
   
