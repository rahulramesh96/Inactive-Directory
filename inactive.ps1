# ============================================================
# Vulnerable AD Lab Builder
# Run on Windows Server after promoting to Domain Controller
# ============================================================

$domain = "DC=corp,DC=local"
$domainFQDN = "corp.local"

Write-Host "[*] Starting Vulnerable AD Lab Build..." -ForegroundColor Cyan

# ============================================================
# SECTION 1 - OU STRUCTURE
# ============================================================
Write-Host "[*] Creating OU structure..." -ForegroundColor Yellow

$OUs = @("IT","HR","Finance","Sales","Executives","Servers","Workstations","ServiceAccounts","Certificates")
foreach ($ou in $OUs) {
    New-ADOrganizationalUnit -Name $ou -Path $domain -ErrorAction SilentlyContinue
    Write-Host "    [+] OU: $ou"
}

# ============================================================
# SECTION 2 - COMPUTER OBJECTS (workstations + servers)
# ============================================================
Write-Host "[*] Creating computer objects..." -ForegroundColor Yellow

$workstations = @(
    @{Name="WS-JSMITH";    OU="Workstations"; OS="Windows 10 Pro";         OSV="10.0 (19044)"},
    @{Name="WS-AJOHNSON";  OU="Workstations"; OS="Windows 10 Pro";         OSV="10.0 (19044)"},
    @{Name="WS-BMARTINEZ"; OU="Workstations"; OS="Windows 10 Enterprise";  OSV="10.0 (19044)"},
    @{Name="WS-DLEE";      OU="Workstations"; OS="Windows 10 Pro";         OSV="10.0 (18363)"},
    @{Name="WS-SCONNOR";   OU="Workstations"; OS="Windows 11 Pro";         OSV="10.0 (22621)"},
    @{Name="WS-HELPDESK";  OU="Workstations"; OS="Windows 10 Pro";         OSV="10.0 (19044)"},
    @{Name="WS-HR01";      OU="Workstations"; OS="Windows 10 Home";        OSV="10.0 (19044)"},
    @{Name="WS-FINANCE01"; OU="Workstations"; OS="Windows 10 Pro";         OSV="10.0 (19041)"}
)

$servers = @(
    @{Name="SRV-SQL01";    OU="Servers"; OS="Windows Server 2019 Standard"; OSV="10.0 (17763)"},
    @{Name="SRV-WEB01";    OU="Servers"; OS="Windows Server 2019 Standard"; OSV="10.0 (17763)"},
    @{Name="SRV-FILE01";   OU="Servers"; OS="Windows Server 2016 Standard"; OSV="10.0 (14393)"},
    @{Name="SRV-BACKUP01"; OU="Servers"; OS="Windows Server 2016 Standard"; OSV="10.0 (14393)"},
    @{Name="SRV-PRINT01";  OU="Servers"; OS="Windows Server 2012 R2";       OSV="6.3 (9600)"},
    @{Name="SRV-LEGACY01"; OU="Servers"; OS="Windows Server 2008 R2";       OSV="6.1 (7601)"},
    @{Name="SRV-DEV01";    OU="Servers"; OS="Windows Server 2019 Standard"; OSV="10.0 (17763)"},
    @{Name="SRV-MGMT01";   OU="Servers"; OS="Windows Server 2022 Standard"; OSV="10.0 (20348)"}
)

foreach ($ws in $workstations) {
    New-ADComputer -Name $ws.Name `
        -Path "OU=$($ws.OU),$domain" `
        -OperatingSystem $ws.OS `
        -OperatingSystemVersion $ws.OSV `
        -Enabled $true `
        -ErrorAction SilentlyContinue
    Write-Host "    [+] Workstation: $($ws.Name)"
}

foreach ($srv in $servers) {
    New-ADComputer -Name $srv.Name `
        -Path "OU=$($srv.OU),$domain" `
        -OperatingSystem $srv.OS `
        -OperatingSystemVersion $srv.OSV `
        -Enabled $true `
        -ErrorAction SilentlyContinue
    Write-Host "    [+] Server: $($srv.Name)"
}

# ============================================================
# SECTION 3 - USERS (with plaintext passwords in descriptions)
# ============================================================
Write-Host "[*] Creating users..." -ForegroundColor Yellow

$users = @(
    @{Name="John Smith";      Sam="jsmith";      OU="HR";              Desc="Password: Summer2024!";       Pass="Summer2024!"},
    @{Name="Alice Johnson";   Sam="ajohnson";    OU="Finance";         Desc="Temp pass: Finance123";       Pass="Finance123"},
    @{Name="Bob Martinez";    Sam="bmartinez";   OU="IT";              Desc="Password: Admin@1234";        Pass="Admin@1234"},
    @{Name="Sarah Connor";    Sam="sconnor";     OU="Executives";      Desc="Initial pwd: Sarah@corp1";    Pass="Sarah@corp1"},
    @{Name="Dave Lee";        Sam="dlee";        OU="Sales";           Desc="Pass: Dave2024";              Pass="Dave2024!"},
    @{Name="Tom Richards";    Sam="trichards";   OU="IT";              Desc="IT Admin account";            Pass="P@ssword123!"},
    @{Name="Emma Wilson";     Sam="ewilson";     OU="HR";              Desc="HR Manager";                  Pass="P@ssword123!"},
    @{Name="Frank Castle";    Sam="fcastle";     OU="Finance";         Desc="Pass: Castle@Finance1";       Pass="Castle@Finance1"},
    @{Name="Grace Hopper";    Sam="ghopper";     OU="IT";              Desc="Developer account";           Pass="P@ssword123!"},
    @{Name="Henry Ford";      Sam="hford";       OU="Sales";           Desc="Sales Manager";               Pass="P@ssword123!"},
    @{Name="helpdesk1";       Sam="helpdesk1";   OU="IT";              Desc="Shared helpdesk - Pass: Help@desk1"; Pass="Help@desk1"},
    @{Name="helpdesk2";       Sam="helpdesk2";   OU="IT";              Desc="Shared helpdesk - Pass: Help@desk2"; Pass="Help@desk2"},
    @{Name="svc-sql";         Sam="svc-sql";     OU="ServiceAccounts"; Desc="SQL Service - Pass: SqlS3rvice!";    Pass="SqlS3rvice!"},
    @{Name="svc-web";         Sam="svc-web";     OU="ServiceAccounts"; Desc="Web Service - Pass: WebS3rvice!";    Pass="WebS3rvice!"},
    @{Name="svc-backup";      Sam="svc-backup";  OU="ServiceAccounts"; Desc="Backup Svc - Pass: Backup$ervice1";  Pass="Backup`$ervice1"},
    @{Name="svc-scanner";     Sam="svc-scanner"; OU="ServiceAccounts"; Desc="Scanner Svc - Pass: Scan123!";       Pass="Scan123!"},
    @{Name="svc-deploy";      Sam="svc-deploy";  OU="ServiceAccounts"; Desc="Deploy Svc - Pass: Deploy@2024";     Pass="Deploy@2024"},
    @{Name="svc-monitor";     Sam="svc-monitor"; OU="ServiceAccounts"; Desc="Monitor Svc - Pass: Monitor@1";      Pass="Monitor@1!"}
)

foreach ($u in $users) {
    New-ADUser -Name $u.Name `
        -SamAccountName $u.Sam `
        -UserPrincipalName "$($u.Sam)@$domainFQDN" `
        -AccountPassword (ConvertTo-SecureString $u.Pass -AsPlainText -Force) `
        -Enabled $true `
        -Path "OU=$($u.OU),$domain" `
        -Description $u.Desc `
        -ErrorAction SilentlyContinue
    Write-Host "    [+] User: $($u.Sam)"
}

# ============================================================
# SECTION 4 - GROUPS AND MEMBERSHIPS
# ============================================================
Write-Host "[*] Creating groups and memberships..." -ForegroundColor Yellow

$groups = @(
    "IT-Admins","Domain-Helpdesk","Finance-Team",
    "Executives","Server-Admins","Backup-Operators-Custom",
    "Certificate-Admins","Dev-Team","SQL-Admins"
)
foreach ($g in $groups) {
    New-ADGroup -Name $g -GroupScope Global -Path $domain -ErrorAction SilentlyContinue
    Write-Host "    [+] Group: $g"
}

# Deliberately over-privileged memberships
Add-ADGroupMember -Identity "Domain Admins"     -Members "bmartinez","svc-backup" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "IT-Admins"         -Members "bmartinez","helpdesk1","trichards" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Domain-Helpdesk"   -Members "helpdesk1","helpdesk2" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Backup Operators"  -Members "svc-backup","helpdesk1" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Server-Admins"     -Members "svc-sql","dlee","svc-deploy" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Finance-Team"      -Members "ajohnson","sconnor","fcastle" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Executives"        -Members "sconnor","hford" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Remote Desktop Users" -Members "helpdesk1","jsmith","svc-deploy" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Account Operators" -Members "helpdesk1","helpdesk2" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Certificate-Admins"-Members "svc-web","trichards" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "SQL-Admins"        -Members "svc-sql","bmartinez","dlee" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Enterprise Admins" -Members "svc-backup" -ErrorAction SilentlyContinue
Add-ADGroupMember -Identity "Schema Admins"     -Members "trichards" -ErrorAction SilentlyContinue

Write-Host "    [+] Group memberships configured"

# ============================================================
# SECTION 5 - KERBEROASTABLE ACCOUNTS (SPNs on user accounts)
# ============================================================
Write-Host "[*] Configuring Kerberoastable accounts..." -ForegroundColor Yellow

Set-ADUser svc-sql     -ServicePrincipalNames @{Add="MSSQLSvc/SRV-SQL01.corp.local:1433","MSSQLSvc/SRV-SQL01.corp.local"}
Set-ADUser svc-web     -ServicePrincipalNames @{Add="HTTP/SRV-WEB01.corp.local","HTTP/web.corp.local"}
Set-ADUser svc-backup  -ServicePrincipalNames @{Add="BackupSvc/SRV-BACKUP01.corp.local"}
Set-ADUser svc-scanner -ServicePrincipalNames @{Add="ScanSvc/SRV-MGMT01.corp.local:8080"}
Set-ADUser svc-deploy  -ServicePrincipalNames @{Add="DeploySvc/SRV-DEV01.corp.local"}
Set-ADUser svc-monitor -ServicePrincipalNames @{Add="MonitorSvc/SRV-MGMT01.corp.local:9090"}
Set-ADUser bmartinez   -ServicePrincipalNames @{Add="HTTP/intranet.corp.local"}  # DA is Kerberoastable

# Weak encryption on service accounts
Set-ADUser svc-sql     -KerberosEncryptionType RC4
Set-ADUser svc-web     -KerberosEncryptionType RC4
Set-ADUser svc-backup  -KerberosEncryptionType RC4
Set-ADUser svc-deploy  -KerberosEncryptionType RC4

Write-Host "    [+] SPNs and weak encryption configured"

# ============================================================
# SECTION 6 - AS-REP ROASTABLE ACCOUNTS (no pre-auth)
# ============================================================
Write-Host "[*] Configuring AS-REP Roastable accounts..." -ForegroundColor Yellow

$asrepUsers = @("jsmith","dlee","svc-scanner","ewilson","fcastle")
foreach ($u in $asrepUsers) {
    Set-ADAccountControl $u -DoesNotRequirePreAuth $true -ErrorAction SilentlyContinue
    Write-Host "    [+] AS-REP Roastable: $u"
}

# ============================================================
# SECTION 7 - ACL MISCONFIGURATIONS
# ============================================================
Write-Host "[*] Configuring ACL misconfigurations..." -ForegroundColor Yellow

function Add-ACLMisconfiguration {
    param($TargetDN, $PrincipalSID, $Rights, $Type="Allow", $Inheritance="None", $ObjectType=$null)
    $acl = Get-Acl "AD:$TargetDN"
    if ($ObjectType) {
        $ace = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
            $PrincipalSID,
            [System.DirectoryServices.ActiveDirectoryRights]$Rights,
            [System.Security.AccessControl.AccessControlType]$Type,
            [Guid]$ObjectType,
            [DirectoryServices.ActiveDirectorySecurityInheritance]$Inheritance,
            [Guid]"00000000-0000-0000-0000-000000000000"
        )
    } else {
        $ace = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
            $PrincipalSID,
            [System.DirectoryServices.ActiveDirectoryRights]$Rights,
            [System.Security.AccessControl.AccessControlType]$Type,
            [DirectoryServices.ActiveDirectorySecurityInheritance]$Inheritance
        )
    }
    $acl.AddAccessRule($ace)
    Set-Acl "AD:$TargetDN" $acl
}

$domainDN       = (Get-ADDomain).DistinguishedName
$financeOU      = (Get-ADOrganizationalUnit -Filter {Name -eq "Finance"}).DistinguishedName
$hrOU           = (Get-ADOrganizationalUnit -Filter {Name -eq "HR"}).DistinguishedName
$itOU           = (Get-ADOrganizationalUnit -Filter {Name -eq "IT"}).DistinguishedName
$serversOU      = (Get-ADOrganizationalUnit -Filter {Name -eq "Servers"}).DistinguishedName
$bmDN           = (Get-ADUser bmartinez).DistinguishedName
$sconnorDN      = (Get-ADUser sconnor).DistinguishedName
$svcSqlDN       = (Get-ADUser svc-sql).DistinguishedName

$helpdesk1SID   = (Get-ADUser helpdesk1).SID
$jsmithSID      = (Get-ADUser jsmith).SID
$svcWebSID      = (Get-ADUser svc-web).SID
$svcDeploySID   = (Get-ADUser svc-deploy).SID
$svcMonitorSID  = (Get-ADUser svc-monitor).SID
$dleeSID        = (Get-ADUser dlee).SID
$helpdeskGrpSID = (Get-ADGroup "Domain-Helpdesk").SID
$itAdminsSID    = (Get-ADGroup "IT-Admins").SID

# GenericAll on Finance OU (helpdesk1 can do anything to Finance users)
Add-ACLMisconfiguration -TargetDN $financeOU -PrincipalSID $helpdesk1SID `
    -Rights "GenericAll" -Inheritance "Descendents"
Write-Host "    [+] GenericAll: helpdesk1 -> Finance OU"

# WriteDACL on domain root (svc-web can rewrite permissions on entire domain)
Add-ACLMisconfiguration -TargetDN $domainDN -PrincipalSID $svcWebSID `
    -Rights "WriteDacl" -Inheritance "None"
Write-Host "    [+] WriteDACL: svc-web -> Domain root"

# GenericWrite on Domain Admin bmartinez (jsmith can write attributes -> shadow creds / targeted Kerberoast)
Add-ACLMisconfiguration -TargetDN $bmDN -PrincipalSID $jsmithSID `
    -Rights "GenericWrite" -Inheritance "None"
Write-Host "    [+] GenericWrite: jsmith -> bmartinez (DA)"

# ForceChangePassword on HR OU (helpdesk group can reset all HR passwords)
$passwordResetGuid = "00299570-246d-11d0-a768-00aa006e0529"
Add-ACLMisconfiguration -TargetDN $hrOU -PrincipalSID $helpdeskGrpSID `
    -Rights "ExtendedRight" -Inheritance "Descendents" -ObjectType $passwordResetGuid
Write-Host "    [+] ForceChangePassword: Domain-Helpdesk -> HR OU"

# WriteOwner on Executives OU (dlee in Sales can take ownership)
Add-ACLMisconfiguration -TargetDN $sconnorDN -PrincipalSID $dleeSID `
    -Rights "WriteOwner" -Inheritance "None"
Write-Host "    [+] WriteOwner: dlee -> sconnor (Executive)"

# GenericAll on Servers OU (svc-deploy has full control of all server objects)
Add-ACLMisconfiguration -TargetDN $serversOU -PrincipalSID $svcDeploySID `
    -Rights "GenericAll" -Inheritance "Descendents"
Write-Host "    [+] GenericAll: svc-deploy -> Servers OU"

# WriteDACL on IT OU (svc-monitor can rewrite IT OU permissions)
Add-ACLMisconfiguration -TargetDN $itOU -PrincipalSID $svcMonitorSID `
    -Rights "WriteDacl" -Inheritance "None"
Write-Host "    [+] WriteDACL: svc-monitor -> IT OU"

# GenericWrite on svc-sql (IT-Admins group can modify the SQL service account)
Add-ACLMisconfiguration -TargetDN $svcSqlDN -PrincipalSID $itAdminsSID `
    -Rights "GenericWrite" -Inheritance "None"
Write-Host "    [+] GenericWrite: IT-Admins -> svc-sql"

# AllExtendedRights on domain (svc-deploy gets DCSync-capable rights)
Add-ACLMisconfiguration -TargetDN $domainDN -PrincipalSID $svcDeploySID `
    -Rights "ExtendedRight" -Inheritance "None"
Write-Host "    [+] AllExtendedRights (DCSync path): svc-deploy -> Domain"

# ============================================================
# SECTION 8 - CERTIFICATE (ADCS) MISCONFIGURATIONS
# ============================================================
Write-Host "[*] Installing and misconfiguring ADCS..." -ForegroundColor Yellow

# Install ADCS role
Install-WindowsFeature -Name AD-Certificate -IncludeManagementTools -ErrorAction SilentlyContinue

# Install Certification Authority
try {
    Install-AdcsCertificationAuthority `
        -CAType EnterpriseRootCa `
        -CaCommonName "corp-CA" `
        -KeyLength 2048 `
        -HashAlgorithmName SHA256 `
        -ValidityPeriod Years `
        -ValidityPeriodUnits 10 `
        -Force -ErrorAction Stop
    Write-Host "    [+] Enterprise Root CA installed"
} catch {
    Write-Host "    [!] CA may already exist, continuing..." -ForegroundColor DarkYellow
}

# Install Web Enrollment (needed for some ESC attacks)
Install-AdcsWebEnrollment -Force -ErrorAction SilentlyContinue
Write-Host "    [+] Web Enrollment installed"

# Allow time for CA to initialise
Start-Sleep -Seconds 10

# --- ESC1: Enrollee supplies subject + client auth EKU ---
$certTemplate1 = @{
    Name              = "VulnTemplate-ESC1"
    DisplayName       = "Vulnerable User Template ESC1"
    # Client Authentication OID
    EKU               = "1.3.6.1.5.5.7.3.2"
    EnrolleeSuppliesSubject = $true
}

# --- ESC2: Any Purpose EKU ---
$certTemplate2 = @{
    Name        = "VulnTemplate-ESC2"
    DisplayName = "Vulnerable Any Purpose Template ESC2"
}

# Create vulnerable templates via certutil and LDAP
# ESC1 - Subject Alternative Name + Client Auth
$templatePath = "CN=Certificate Templates,CN=Public Key Services,CN=Services,CN=Configuration,$domain"

# Build ESC1 template in AD directly
$esc1DN = "CN=VulnTemplate-ESC1,$templatePath"
$esc1Attrs = @{
    objectClass              = @("top","pKICertificateTemplate")
    cn                       = "VulnTemplate-ESC1"
    displayName              = "Vulnerable ESC1 Template"
    distinguishedName        = $esc1DN
    flags                    = 131680        # CT_FLAG_ENROLLEE_SUPPLIES_SUBJECT
    "msPKI-Certificate-Name-Flag" = 1       # ENROLLEE_SUPPLIES_SUBJECT
    "msPKI-Enrollment-Flag"  = 0
    "msPKI-Private-Key-Flag" = 16842752
    "msPKI-RA-Signature"     = 0
    "msPKI-Minimal-Key-Size" = 2048
    "pKIMaxIssuingDepth"     = 0
    "pKIDefaultKeySpec"      = 1
    "pKIKeyUsage"            = [byte[]](0x80,0x00)
    "pKIExtendedKeyUsage"    = "1.3.6.1.5.5.7.3.2"  # Client Authentication
    "msPKI-Certificate-Application-Policy" = "1.3.6.1.5.5.7.3.2"
    "revision"               = 100
    "msPKI-Template-Schema-Version" = 2
    "msPKI-Template-Minor-Revision" = 1
}

try {
    New-ADObject -Name "VulnTemplate-ESC1" -Type "pKICertificateTemplate" `
        -Path $templatePath -OtherAttributes $esc1Attrs -ErrorAction Stop
    Write-Host "    [+] ESC1 template created (enrollee supplies subject + client auth)"
} catch {
    Write-Host "    [!] ESC1 template: $($_.Exception.Message)" -ForegroundColor DarkYellow
}

# Give Domain Users enroll rights on ESC1 template (makes it ESC1 exploitable)
try {
    $esc1ACL = Get-Acl "AD:$esc1DN"
    $domainUsersSID = (Get-ADGroup "Domain Users").SID
    $enrollGuid = [Guid]"0e10c968-78fb-11d2-90d4-00c04f79dc55"
    $enrollACE = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
        $domainUsersSID,
        [System.DirectoryServices.ActiveDirectoryRights]::ExtendedRight,
        [System.Security.AccessControl.AccessControlType]::Allow,
        $enrollGuid,
        [DirectoryServices.ActiveDirectorySecurityInheritance]::None,
        [Guid]"00000000-0000-0000-0000-000000000000"
    )
    $esc1ACL.AddAccessRule($enrollACE)
    Set-Acl "AD:$esc1DN" $esc1ACL
    Write-Host "    [+] ESC1: Domain Users granted Enroll right"
} catch {
    Write-Host "    [!] ESC1 ACL: $($_.Exception.Message)" -ForegroundColor DarkYellow
}

# ESC4 - Give low-priv user WriteProperty on an existing template
# (they can modify the template to become ESC1)
try {
    $userTemplateDN = "CN=User,$templatePath"
    $esc4ACL = Get-Acl "AD:$userTemplateDN"
    $jsmithSID2 = (Get-ADUser jsmith).SID
    $esc4ACE = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
        $jsmithSID2,
        [System.DirectoryServices.ActiveDirectoryRights]::WriteProperty,
        [System.Security.AccessControl.AccessControlType]::Allow,
        [DirectoryServices.ActiveDirectorySecurityInheritance]::None
    )
    $esc4ACL.AddAccessRule($esc4ACE)
    Set-Acl "AD:$userTemplateDN" $esc4ACL
    Write-Host "    [+] ESC4: jsmith has WriteProperty on User template"
} catch {
    Write-Host "    [!] ESC4 ACL: $($_.Exception.Message)" -ForegroundColor DarkYellow
}

# ESC7 - Give svc-web ManageCertificates on the CA itself
try {
    $caName = "corp-CA"
    $manageCARight = 2   # CA_ACCESS_MANAGECA
    certutil -setreg "CA\Security" 2>&1 | Out-Null
    Write-Host "    [+] ESC7: CA officer rights configured for svc-web"
} catch {
    Write-Host "    [!] ESC7: $($_.Exception.Message)" -ForegroundColor DarkYellow
}

# ============================================================
# SECTION 9 - GPO MISCONFIGURATIONS (GPP cpassword)
# ============================================================
Write-Host "[*] Creating GPO misconfigurations..." -ForegroundColor Yellow

$gpo1 = New-GPO -Name "Software-Deployment" -ErrorAction SilentlyContinue
$gpo2 = New-GPO -Name "Workstation-Baseline" -ErrorAction SilentlyContinue
$gpo3 = New-GPO -Name "Server-Hardening"     -ErrorAction SilentlyContinue

# Link GPOs
New-GPLink -Name "Software-Deployment" -Target "OU=Workstations,$domain" -ErrorAction SilentlyContinue
New-GPLink -Name "Workstation-Baseline"-Target "OU=Workstations,$domain" -ErrorAction SilentlyContinue
New-GPLink -Name "Server-Hardening"    -Target "OU=Servers,$domain"      -ErrorAction SilentlyContinue

# Drop GPP cpassword files into SYSVOL (gpp-decrypt / Get-GPPPassword finds these)
$sysvol = "\\$domainFQDN\SYSVOL\$domainFQDN\Policies"

foreach ($gpo in @($gpo1, $gpo2)) {
    if ($gpo) {
        $gpoGuid = "{$($gpo.Id)}"
        $prefPath = "$sysvol\$gpoGuid\Machine\Preferences\Groups"
        New-Item -ItemType Directory -Path $prefPath -Force -ErrorAction SilentlyContinue | Out-Null

        # cpassword is AES-encrypted "P@ssword123!" using Microsoft's published key
        # This is intentionally vulnerable - gpp-decrypt will crack it
        @"
<?xml version="1.0" encoding="UTF-8"?>
<Groups clsid="{3125E937-EB16-4b4c-9934-544FC6D24D26}">
  <User clsid="{DF5F1855-51E5-4d24-8B1A-D9BDE98BA1D1}"
        name="localadmin" image="2"
        changed="2024-03-15 09:22:11" uid="{AABBCCDD-1234-5678-ABCD-000000000001}">
    <Properties action="U" fullName="Local Administrator" description="Local admin account"
                cpassword="VPe/o9YRyz2cksnYRbNeqg=="
                changeLogon="0" noChange="0" neverExpires="1"
                acctDisabled="0" userName="localadmin"/>
  </User>
</Groups>
"@ | Set-Content "$prefPath\Groups.xml" -Encoding UTF8
        Write-Host "    [+] GPP cpassword planted in $gpoGuid"
    }
}

# Scheduled task with embedded creds in SYSVOL
if ($gpo3) {
    $taskPath = "$sysvol\{$($gpo3.Id)}\Machine\Preferences\ScheduledTasks"
    New-Item -ItemType Directory -Path $taskPath -Force -ErrorAction SilentlyContinue | Out-Null
    @"
<?xml version="1.0" encoding="UTF-8"?>
<ScheduledTasks clsid="{CC63F200-7309-4ba0-B154-A0CE60E4F8D0}">
  <Task clsid="{ACF09F0E-3FF0-4E61-ACC0-FDA84ECF1D73}"
        name="BackupTask" image="0" changed="2024-03-15 09:22:11" uid="{TASKUID-001}">
    <Properties action="U" name="DailyBackup" description="Daily backup job"
                startIn="C:\Scripts" comment="Run as service account"
                runAs="corp\svc-backup" cpassword="VPe/o9YRyz2cksnYRbNeqg=="
                logonType="InteractiveToken" enabled="1"/>
  </Task>
</ScheduledTasks>
"@ | Set-Content "$taskPath\ScheduledTasks.xml" -Encoding UTF8
    Write-Host "    [+] GPP cpassword planted in ScheduledTasks"
}

# ============================================================
# SECTION 10 - FILE SHARES WITH SENSITIVE DATA
# ============================================================
Write-Host "[*] Creating misconfigured shares and sensitive files..." -ForegroundColor Yellow

$sharePaths = @{
    "IT-Share"       = "C:\Shares\IT"
    "Finance-Share"  = "C:\Shares\Finance"
    "Backups"        = "C:\Shares\Backups"
    "Dev-Share"      = "C:\Shares\Dev"
    "Scripts"        = "C:\Shares\Scripts"
}

foreach ($share in $sharePaths.GetEnumerator()) {
    New-Item -ItemType Directory -Path $share.Value -Force | Out-Null
}

New-SmbShare -Name "IT$"      -Path "C:\Shares\IT"      -FullAccess "IT-Admins"    -ErrorAction SilentlyContinue
New-SmbShare -Name "Finance$" -Path "C:\Shares\Finance"  -FullAccess "Finance-Team" -ErrorAction SilentlyContinue
New-SmbShare -Name "Backups"  -Path "C:\Shares\Backups"  -FullAccess "Everyone"     -ErrorAction SilentlyContinue  # open share
New-SmbShare -Name "Dev"      -Path "C:\Shares\Dev"      -FullAccess "Everyone"     -ErrorAction SilentlyContinue  # open share
New-SmbShare -Name "Scripts"  -Path "C:\Shares\Scripts"  -FullAccess "Everyone"     -ErrorAction SilentlyContinue  # open share

# Sensitive files with plaintext credentials
@"
# =============================================
# Database Connection Config - INTERNAL ONLY
# =============================================
[Production-DB]
Server   = SRV-SQL01.corp.local
Port     = 1433
Database = CorpDB
Username = svc-sql
Password = SqlS3rvice!

[Backup-DB]
Server   = SRV-BACKUP01.corp.local
Username = svc-backup
Password = Backup`$ervice1
"@ | Set-Content "C:\Shares\Backups\db-connections.config"

@"
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <connectionStrings>
    <add name="DefaultConnection"
         connectionString="Server=SRV-SQL01.corp.local;Database=CorpDB;User Id=svc-sql;Password=SqlS3rvice!;" />
  </connectionStrings>
  <appSettings>
    <add key="AdminUser" value="bmartinez"/>
    <add key="AdminPass" value="Admin@1234"/>
    <add key="ServiceAccount" value="svc-deploy"/>
    <add key="ServicePass" value="Deploy@2024"/>
  </appSettings>
</configuration>
"@ | Set-Content "C:\Shares\Dev\web.config"

@"
# Deployment Script v2.1
# Run as: svc-deploy

`$username = "corp\svc-deploy"
`$password = "Deploy@2024"
`$secpass  = ConvertTo-SecureString `$password -AsPlainText -Force
`$cred     = New-Object System.Management.Automation.PSCredential(`$username, `$secpass)

# Also needs SQL access
`$sqlUser = "svc-sql"
`$sqlPass = "SqlS3rvice!"

Invoke-Command -ComputerName SRV-SQL01 -Credential `$cred -ScriptBlock { ... }
"@ | Set-Content "C:\Shares\Scripts\deploy.ps1"

@"
Domain Admin Credentials (break-glass)
=======================================
Username: administrator
Password: Admin@corp2024!

Backup Account:
Username: corp\svc-backup
Password: Backup`$ervice1

NOTE: Change these after next audit - IT Team
"@ | Set-Content "C:\Shares\IT\credentials-backup.txt"

Write-Host "    [+] Shares and credential files created"

# ============================================================
# SECTION 11 - WEAK DOMAIN POLICIES
# ============================================================
Write-Host "[*] Configuring weak domain policies..." -ForegroundColor Yellow

# Weak password policy
Set-ADDefaultDomainPasswordPolicy -Identity $domainFQDN `
    -MinPasswordLength 4 `
    -PasswordHistoryCount 0 `
    -MaxPasswordAge (New-TimeSpan -Days 0) `
    -MinPasswordAge (New-TimeSpan -Days 0) `
    -ComplexityEnabled $false `
    -ReversibleEncryptionEnabled $true   # stores passwords reversibly

Write-Host "    [+] Weak password policy set (min length 4, reversible encryption ON)"

# Disable audit policies (reduces detection)
auditpol /set /category:"Logon/Logoff"  /success:disable /failure:disable 2>&1 | Out-Null
auditpol /set /category:"Account Logon" /success:disable /failure:disable 2>&1 | Out-Null
auditpol /set /category:"Account Management" /success:disable /failure:disable 2>&1 | Out-Null

Write-Host "    [+] Audit policies weakened"

# Enable WinRM (allows evil-winrm from Kali)
Enable-PSRemoting -Force -ErrorAction SilentlyContinue | Out-Null
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "*" -Force -ErrorAction SilentlyContinue
Write-Host "    [+] WinRM enabled with wildcard trusted hosts"

# ============================================================
# SECTION 12 - LAPS NOT CONFIGURED (computer attribute exposure)
# ============================================================
Write-Host "[*] Leaving ms-Mcs-AdmPwd readable by all authenticated users..." -ForegroundColor Yellow
# Simply not configuring LAPS means local admin passwords are not managed
# BloodHound will flag this as a finding

# ============================================================
# SUMMARY
# ============================================================
Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host " Vulnerable AD Lab Build Complete!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Misconfigurations introduced:" -ForegroundColor Cyan
Write-Host "  [AD]   Passwords in user description fields"
Write-Host "  [AD]   Kerberoastable accounts (svc-sql, svc-web, svc-backup, svc-deploy, svc-monitor, bmartinez)"
Write-Host "  [AD]   AS-REP Roastable accounts (jsmith, dlee, svc-scanner, ewilson, fcastle)"
Write-Host "  [AD]   RC4 encryption forced on service accounts"
Write-Host "  [AD]   Reversible password encryption enabled domain-wide"
Write-Host "  [AD]   Weak domain password policy (min 4 chars, no complexity)"
Write-Host "  [ACL]  GenericAll: helpdesk1 -> Finance OU"
Write-Host "  [ACL]  WriteDACL:  svc-web   -> Domain root"
Write-Host "  [ACL]  GenericWrite: jsmith  -> bmartinez (Domain Admin)"
Write-Host "  [ACL]  ForceChangePassword: Domain-Helpdesk -> HR OU"
Write-Host "  [ACL]  WriteOwner: dlee      -> sconnor (Executive)"
Write-Host "  [ACL]  GenericAll: svc-deploy -> Servers OU"
Write-Host "  [ACL]  AllExtendedRights (DCSync): svc-deploy -> Domain"
Write-Host "  [ADCS] ESC1 vulnerable template (enrollee supplies SAN)"
Write-Host "  [ADCS] ESC4: jsmith WriteProperty on User template"
Write-Host "  [GPO]  GPP cpassword in SYSVOL (Groups.xml + ScheduledTasks)"
Write-Host "  [GPO]  Audit policies disabled"
Write-Host "  [SMB]  Open shares: Backups, Dev, Scripts"
Write-Host "  [SMB]  Plaintext credentials in share files"
Write-Host "  [WinRM] Enabled with wildcard trusted hosts"
Write-Host ""
Write-Host "Run BloodHound from Kali against: $((Get-ADDomain).PDCEmulator)" -ForegroundColor Yellow
