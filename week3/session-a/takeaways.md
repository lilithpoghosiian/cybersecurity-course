Week 3, Session A: what I learned



&#x20;1. Prompt engineering

A good prompt gives a good answer. I should say what I want, give the details and show the exact error. For example, when I sent the full error text or a screenshot, the answer was much more useful. I must also check the answer, because AI can make mistakes.



2\. Client and server

A client asks and a server answers. They are roles, so one machine can be both. In my lab WS01 was the client and lab-server was the server when I downloaded my log files. A server answers anyone who asks correctly, so it needs protection.



3\. What happens when I type google.com

First the browser finds the IP address with DNS. Then it connects to the server, checks its certificate and makes the connection secure. After that it sends a request and receives the page. All this takes about one second.



4\. OSI layers

The OSI model divides this work into seven layers.



7 Application: the browser writes the request

6 Presentation: the data is encrypted

5 Session: the conversation stays open

4 Transport: TCP or UDP and the ports

3 Network: IP addresses and routing

2 Data link: MAC addresses and ARP

1 Physical: cable or Wi-Fi signal



The message goes down from 7 to 1 on my computer and up from 1 to 7 on the server. My firewall rules worked with layer 3 (IP address) and layer 4 (TCP, UDP and ports).



5\. DNS

DNS turns a name into an IP address. My computer asks a resolver. If it does not know the answer, it asks the root server, then the server for the domain ending, for example .am, and then the name server of the site. I saw a DNS problem myself when my computer could not find github.com.



The main DNS records are:



A: IPv4 address

AAAA: IPv6 address

CNAME: another name for the same site

MX: mail server

NS: name server

TXT: text information



Attackers can use names that look almost the same as the real ones. I should read the site name from the right side.



6\. Ports and services

The IP address finds the machine and the port finds the program. The ports I want to remember are:



22 SSH

53 DNS

80 HTTP

443 HTTPS

445 file sharing

3389 remote desktop



TCP starts with three messages, called a handshake. In my tcpdump log I saw only the first message, because the firewall blocked the connection. UDP sends data without a handshake.



7\. DHCP, ARP and routing

DHCP gives a computer its IP address, the router address and the DNS server. ARP asks everyone in the local network who has an IP address and gets the MAC address. In my log DC01 was asking for 10.10.10.1. Routing sends packets from one router to the next until they reach the server. DHCP and ARP trust the answer they get, so an attacker in the same network can send a false one.



8\. Defense and logs

Every step leaves a record. DNS logs show which names were searched. Firewall logs show who connected to which port. Web server logs show which page was asked for and what the answer was. Different logs together help me to understand what happened. Protection is also needed on more than one layer, because one firewall is not enough.



9\. HTTPS

HTTPS protects the data on the way. But the padlock does not mean that the site is honest. A fake site can have a padlock too.



***My main lesson***

A failed connection is not enough proof that the firewall works. **I also need to look at the logs. In my lab tcpdump showed that the packets arrived, and the firewall counters showed that they were blocked.**

