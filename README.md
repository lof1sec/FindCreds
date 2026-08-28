# FindCreds
FindCreds: Windows Password Searcher

## Usage

You can run the script with default parameters or specify custom parameters for the search path, output file, extensions, and exclusions.

```powershell
# Run with default settings (searches C:\)
.\FindCreds.ps1

# Run on a specific path and output file
.\FindCreds.ps1 -SearchPath "D:\Projects" -OutputFile "D_Drive_Results.txt"

# Search specific extensions
.\FindCreds.ps1 -SearchPath "C:\inetpub" -Extensions @(".config", ".xml")
```

### Example Output

```powershell
PS C:\Users\user\Downloads> .\FindCreds.ps1

::::: FindCreds: Windows Password Searcher :::::
by Lof1 ;)



[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\domain.xml
    Line 41 >> <property name="Password" value="APP"></property>

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\domain.xml
    Line 116 >> <property name="dynamic.username.password" value="false"></property>

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\domain.xml
    Line 124 >> <property name="dynamic.username.password" value="false"></property>

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\domain.xml
    Line 293 >> <property name="dynamic.username.password" value="false"></property>

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\domain.xml
    Line 301 >> <property name="dynamic.username.password" value="false"></property>

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\wss-server-config-1.0.xml
    Line 123 >> Password="false"

[+] Possible password found in: C:\glassfish4\glassfish\domains\domain1\config\wss-server-config-2.0.xml
    Line 112 >> Password="false"

[+] Possible password found in: C:\glassfish4\glassfish\lib\appclient\wss-client-config-1.0.xml
    Line 121 >> Password="false"

[+] Possible password found in: C:\glassfish4\glassfish\lib\appclient\wss-client-config-2.0.xml
    Line 114 >> Password="false"

[+] Possible password found in: C:\Program Files\AdoptOpenJDK\jdk-8.0.292.10-hotspot\sample\nio\server\README.txt
    Line 200 >> Password=passphrase

[+] Possible password found in: C:\SynaMan\config\AppConfig.xml
    Line 28 >> <parameter name="smtpPassword" type="1" value="KingOfAtlantis"></parameter>

[+] Possible password found in: C:\SynaMan\config\StaticConfig.xml
    Line 6 >> Password>manager
Script Folder Found:  C:\Program Files\AdoptOpenJDK\jdk-8.0.292.10-hotspot\sample\scripting\scriptpad\src\scripts
Script Folder Found:  C:\Program Files\VMware\VMware Tools\serviceDiscovery\scripts
Script Folder Found:  C:\ProgramData\Microsoft\UEV\Scripts
Script Folder Found:  C:\Users\All Users\Microsoft\UEV\Scripts
Script Folder Found:  C:\Windows\Setup\Scripts
Script Folder Found:  C:\Windows\System32\GroupPolicy\Machine\Scripts

[+] Scan complete. Results saved to FindCreds_Results.txt
```
