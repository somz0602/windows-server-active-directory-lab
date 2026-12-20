Windows Server 2022 Active Directory Lab
I built this Active Directory lab in VirtualBox on Windows Server 2022 to practice setting up a domain and automating user provisioning with PowerShell.

Lab Environment
Domain: somila.local

Domain Controller: DC01 (192.168.56.10/24)

Platform: Oracle VirtualBox (Host-Only Network)

Roles Configured: Active Directory Domain Services (AD DS) and DNS

What This Repo Contains
setup-ad-structure.ps1 - A PowerShell script that automatically creates the Organizational Unit (OU) structure, security groups, and user accounts from a CSV file. Passwords are secured using SecureString rather than hardcoded.

users.csv - A sample roster of four users across IT, HR, and Finance used to run the automated onboarding process.

01-dc01-ad-ds.png - A Server Manager screenshot showing DC01 is online with AD DS running and a static IP address of 192.168.56.10.

02-aduc-structure.png - A snapshot of Active Directory Users and Computers (ADUC) confirming the accounts were created and the Somila OU layout is in place.

Provisioned Structure
OUs: Somila → Users (IT, HR, Finance), Groups, Computers (Workstations, Servers)

Security Groups: SG-IT-Support, SG-HR-Users, SG-Finance-Users

Sample Users: tmokoena, apatel, sdlamini, lndlovu (required to change their password at first logon)

How to Run the Script
On DC01, run the following in an elevated PowerShell prompt:

PowerShell
$pwd = ConvertTo-SecureString "<YourLabPassword>" -AsPlainText -Force
.\setup-ad-structure.ps1 -DefaultPassword $pwd -CsvPath ".\users.csv"


Verification
Server Manager (AD DS)
![DC01 AD DS Online](01-dc01-ad-ds.png)


Active Directory Users and Computers
![Somila OU Structure](02-aduc-structure.png)
