# Get all network adapters
$adapters = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}

# Create a table to store the results
$results = @()

# Loop through each adapter
foreach ($adapter in $adapters) {
    # Get the adapter's IPv4 addresses
    $ipv4Addresses = Get-NetIPAddress -InterfaceAlias $adapter.Name -AddressFamily IPv4
    
    # Get the adapter's metric value
    $metric = (Get-NetIPInterface -InterfaceAlias $adapter.Name -AddressFamily IPv4).InterfaceMetric
    
    # Get the default gateway
    $gateway = (Get-NetRoute -InterfaceAlias $adapter.Name -AddressFamily IPv4 | Where-Object {$_.DestinationPrefix -eq "0.0.0.0/0"}).NextHop
    
    # Create a new object for the results table
    $result = [PSCustomObject]@{
        Name = $adapter.Name
        Metric = $metric
        IPv4 = ($ipv4Addresses | Where-Object {$_.AddressState -eq "Preferred"}).IPAddress
        Gateway = $gateway
    }
    
    # Add the result to the table
    $results += $result
}

# Display the results in a table format
$results | Format-Table -AutoSize
