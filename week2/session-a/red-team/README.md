# Red team check scripts

These scripts check the CIS controls and print PASS or FAIL. They only read settings and do not change anything.

| Script | Machine | What it checks |
|---|---|---|
| 4.4-windows-server.ps1 | DC01 | Firewall |
| 4.7-windows-server.ps1 | DC01 | Default accounts |
| 5.2-windows-server.ps1 | DC01 | Passwords |
| 7.3-windows-server.ps1 | DC01 | Updates |
| 4.5-windows-workstation.ps1 | WS01 | Firewall |
| 4.7-windows-workstation.ps1 | WS01 | Default accounts |
| 10.1-windows-workstation.ps1 | WS01 | Antivirus |

The scripts were written by AI (Claude). I ran them on my own lab machines.
