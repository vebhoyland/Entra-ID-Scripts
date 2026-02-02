####
# Created by:   Vebjørn Høyland
# Website:      Hoyland.Cloud
# 
# Install required modules
Install-Module Microsoft.Graph.Groups
Install-Module Microsoft.Graph.Identity.DirectoryManagement

# Load required modules
Import-Module Microsoft.Graph.Groups
Import-Module Microsoft.Graph.Identity.DirectoryManagement

# Disconnect and reconnect to Microsoft Graph
Disconnect-MgGraph
Connect-MgGraph -Scopes "Group.ReadWrite.All", "Device.Read.All"

## START VARIABLES ##
## Expected csv formatting:
  # Name
  # laptop-xyzxyz
  # laptop-yzxyz1

# Import the CSV
$computers = Import-Csv -Path "path/to/computers.csv"

# Define the target group
$groupId = "Your-Target-Group-ObjectId"
## END VARIABLES ##

foreach ($computer in $computers) {
    # Get all devices matching the name
    $devices = Get-MgDevice -Filter "displayName eq '$($computer.Name)'"

    if ($devices) {
        foreach ($device in $devices) {
            try {
                # Add each device to the group
                New-MgGroupMember -GroupId $groupId -DirectoryObjectId $device.Id
                Write-Host "Added $($computer.Name) (ID: $($device.Id)) to group."
            }
            catch {
                Write-Host "ERROR ADDING $($computer.Name) (ID: $($device.Id))."
            }
        }
    } else {
        Write-Host "Device $($computer.Name) not found."
    }
}
