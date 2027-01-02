Week 2, Session B: what I learned



1\. From risk to control

In Week 1 I found risks. In this lesson I learned to choose a real control for each risk. **I cannot fix everything at onc**e, so I start with the most **dangerous risk**. ***For example, my Linux server was open to the network, so I turned on the firewall.***



2\. Vulnerability assessment

A vulnerability is a weak point that an attacker can use. First I find it, then I check how serious it is, fix it and test again. CVSS gives a score from 0 to 10. I understood that the score is not enough. I also need to think about how important the machine is.



3\. SSH and Git

I created an SSH key and connected it to GitHub. The public key is in GitHub and the private key stays only with me. Now I use git pull, git add, git commit and git push from the terminal.



4\. AI and security

AI helps me to work faster, but it can make mistakes. Private data should not be given to AI without permission. When staff use AI and the company does not know about it, **this is called Shadow AI**. An AI router is one gate for all AI requests. It is easy to control, but if it stops, everything stops.



5\. Hardening

CIS tells me what to protect. Then I find the right command for Windows or Linux. On Windows I used PowerShell, and on Linux I used ufw. I give the command in userspace, but the kernel blocks the packets.



6\. Red team and Blue team

Red team looks for weak points and Blue team fixes them. **I was in the Blue team,** and I **applied the controls on my three machines: DC01, WS01 and lab-server.** I also did the Red team part. I prepared check scripts with the help of AI and ran them on my machines. The scripts only check the settings and print PASS or FAIL. They do not change anything. **I learned that FAIL does not always mean a problem in the machine. Sometimes the mistake is in the command.**



7\. Checking a control

I check, fix and check again. I did this for CIS controls 4.4, 4.5, 4.7, 5.2, 7.3 and 10.1. Before hardening the checks showed FAIL, and after hardening they showed PASS. The full script also found a problem that my short check had missed: the labadmin account was allowed to have an empty password. I fixed it and checked again. I also take a snapshot before I change anything.



***My main lesson***

If something is turned on, it does not mean that it protects me. Defender was on, but its signatures were 2656 days old.



&#x20;***Useful links***

MITRE ATT\&CK: https://attack.mitre.org



CIS Controls: https://www.cisecurity.org/controls/cis-controls-list



CVSS explanation: https://www.first.org/cvss/



CVSS v3 calculator: https://nvd.nist.gov/vuln-metrics/cvss/v3-calculator



GitHub SSH: https://docs.github.com/en/authentication/connecting-to-github-with-ssh

