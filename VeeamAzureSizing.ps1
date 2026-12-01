$folderlocation = "C:\VeeamAzureSizingReports"
New-Item -ErrorAction Ignore -Path $folderlocation -ItemType "Directory" | Out-Null

Connect-AzAccount
$subscription = Get-AzSubscription

# Results are collected across ALL subscriptions
$results = @()

foreach ($sub in $subscription) {
    Set-AzContext -SubscriptionId $sub.Id | Out-Null

    $vmlist = Get-AzVM

    foreach ($vm in $vmlist) {

        $vmosdisk = $vm.StorageProfile.OsDisk
        $osdiskdetails = Get-AzDisk -ResourceGroupName $vm.ResourceGroupName -DiskName $vmosdisk.Name

        $totaldatadisk = 0
        foreach ($datadisk in $vm.StorageProfile.DataDisks) {
            $datadiskdetails = Get-AzDisk -ResourceGroupName $vm.ResourceGroupName -DiskName $datadisk.Name
            $totaldatadisk += $datadiskdetails.DiskSizeGB
        }

        $results += [PSCustomObject]@{
            SubscriptionName   = $sub.Name
            SubscriptionId     = $sub.Id
            VMName             = $vm.Name
            OSDiskCapacityGB   = $osdiskdetails.DiskSizeGB
            DataDiskCapacityGB = $totaldatadisk
        }
    }
}

# Export a single file containing every subscription
$filename = Join-Path $folderlocation "Veeam Sizing Output - Azure VMs - All Subscriptions.csv"
$results | Export-Csv -Path $filename -NoTypeInformation

Disconnect-AzAccount | Out-Null
Clear-Host
Write-Host "Please send the file located at $filename to Veeam for review"
pause
