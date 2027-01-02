AI prompts and solved issues



Tool: Claude, used as a chat only (not agentic).

AI explained the problems and suggested commands. I ran every command myself.

AI had no access to my virtual machines or my GitHub account.



Issue 1. tcpdump did not stop

\- Prompt: Ctrl+C does nothing. How do I stop tcpdump?

\- Cause: I had pressed Ctrl+Z, which pauses a program but does not close it.

\- Commands:

&#x20; - `sudo pkill -9 tcpdump`

&#x20; - `sudo timeout 600 tcpdump -i any -nn -l net 10.10.10.0/24 and not arp | tee tcpdump.log`

\- Explanation: `pkill -9` closes a program by its name. `timeout 600` stops it after 600 seconds. `not arp` hides ARP packets. `tee` shows the output and saves it to a file.

\- Result: tcpdump stopped by itself after 10 minutes.



Issue 2. Port 80 was missing in the log

\- Prompt: The first count is 0 and the second is 16. What does it mean?

\- Cause: the port 80 calls were not captured.

\- Commands:

&#x20; - `sudo timeout 120 tcpdump -i any -nn -l net 10.10.10.0/24 and not arp | tee -a tcpdump.log`

&#x20; - `Test-NetConnection 10.10.10.30 -Port 80` (on WS01 and DC01)

\- Explanation: `tee -a` adds new lines to the file and keeps the old ones.

\- Result: 8 packets to port 80 were found.



Issue 3. grep: binary file matches

\- Prompt: Check my output (screenshot).

\- Cause: the log had empty (NUL) bytes, so grep did not treat it as text.

\- Commands:

&#x20; - `tr -d '\\0' < tcpdump.log > clean.log`

&#x20; - `mv clean.log tcpdump.log`

&#x20; - `file tcpdump.log`

\- Explanation: `tr -d` deletes the NUL bytes only. `mv` replaces the old file. `file` shows the file type.

\- Result: ASCII text, and grep worked.



Issue 4. Could not resolve hostname github.com

\- Prompt: (pasted the error)

\- Cause: a temporary DNS or network problem.

\- Commands:

&#x20; - `ipconfig /flushdns`

&#x20; - `ssh -T git@github.com`

\- Explanation: the first command clears saved DNS answers. The second one tests the SSH connection.

\- Result: the connection to GitHub worked.



Issue 5. Permission denied (publickey)

\- Prompt: (pasted the error)

\- Cause: my public key was not added to GitHub.

\- Commands:

&#x20; - `Get-Content $HOME\\.ssh\\id\_ed25519.pub | Set-Clipboard`

&#x20; - `ssh -T git@github.com`

\- Explanation: the first command copies the public key. I pasted it in GitHub, Settings, SSH keys. The private key stays on my computer.

\- Result: "You've successfully authenticated".



Issue 6. Unable to connect to the remote server

\- Prompt: How do I move the log files? (then pasted the error)

\- Cause: the temporary web server had already stopped.

\- Commands:

&#x20; - `sudo ufw allow proto tcp from 10.10.10.20 to any port 8000`

&#x20; - `timeout 1800 python3 -m http.server 8000`

&#x20; - `sudo ufw delete allow proto tcp from 10.10.10.20 to any port 8000`

\- Explanation: the first command allows only WS01. The second one shares the folder for 30 minutes. The last one closes the port again.

\- Result: WS01 downloaded all 3 files.



&#x20;How I know the firewall works

\- Command: `sudo iptables -L ufw-user-input -nv`

\- Explanation: it shows how many packets each rule has blocked.

\- DC01: UDP 68, port 18001 TCP 9, ports 80/443 TCP 18

\- WS01: UDP 61, port 18001 TCP 10, ports 80/443 TCP 25

\- Successful TCP connections in the log: 0

