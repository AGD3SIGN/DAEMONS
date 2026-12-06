# Forgelings and their moves

Generated from data/species.json and data/moves.json by `python3 tools/forgeling_moves.py`. Don't edit by hand; re-run the script after changing the data.

**Effect** is what a move does on top of its damage. "—" means plain damage only. Every move has its own animation (data/moves.json `fx`).

Demo column: **yes** = in the demo, **pending** = placed in a demo area but waiting for your OK, blank = after the demo.

## Roster

| No. | Forgeling | Types | Demo | Upgrades | Moves |
|---|---|---|---|---|---|
| 000 | [Pyrewall](#pyrewall) | Security / Hardware |  | — | 8 |
| 001 | [Chipmunk](#chipmunk) | Hardware | yes | Munkboard at Lv16 | 5 |
| 002 | [Munkboard](#munkboard) | Hardware | yes | Mainmunk at Lv34 | 9 |
| 003 | [Mainmunk](#mainmunk) | Hardware | yes | — | 8 |
| 004 | [Pingo](#pingo) | Network | yes | Pengwan at Lv16 | 5 |
| 005 | [Pengwan](#pengwan) | Network | yes | Gatewaddle at Lv34 | 8 |
| 006 | [Gatewaddle](#gatewaddle) | Network | yes | — | 7 |
| 007 | [Glowbit](#glowbit) | Software | yes | Scriptfly at Lv16 | 5 |
| 008 | [Scriptfly](#scriptfly) | Software | yes | Compilume at Lv34 | 7 |
| 009 | [Compilume](#compilume) | Software | yes | — | 7 |
| 010 | [Wormby](#wormby) | Malware | yes | Wormhole at Lv22 | 4 |
| 011 | [Wormhole](#wormhole) | Malware | yes | — | 6 |
| 012 | [Spigeon](#spigeon) | Malware | yes | Botgeon at Lv25 | 4 |
| 013 | [Botgeon](#botgeon) | Malware | yes | — | 5 |
| 014 | [Cablesnake](#cablesnake) | Network | yes | Patchviper at Lv24 | 4 |
| 015 | [Patchviper](#patchviper) | Network | yes | — | 6 |
| 016 | [Floppit](#floppit) | Legacy | yes | ziphare (item) | 4 |
| 017 | [Ziphare](#ziphare) | Legacy | yes | discohare (sync) | 5 |
| 018 | [Discohare](#discohare) | Legacy | yes | — | 6 |
| 019 | [Dustbunny](#dustbunny) | Peripheral | yes | — | 4 |
| 020 | [Fanbat](#fanbat) | Hardware / Power | yes | — | 6 |
| 021 | [Ramster](#ramster) | Hardware | yes | — | 5 |
| 022 | [Servurtle](#servurtle) | Hardware | yes | — | 6 |
| 023 | [Captchat](#captchat) | Security | yes | — | 5 |
| 024 | [Phishgill](#phishgill) | Malware / Data | yes | — | 5 |
| 025 | [Cumulonimbyte](#cumulonimbyte) | Cloud | yes | — | 5 |
| 028 | [Clawptop](#clawptop) | Hardware | pending | Deskclaw at Lv20 | 5 |
| 029 | [Deskclaw](#deskclaw) | Hardware |  | Crabinet at Lv38 | 7 |
| 030 | [Crabinet](#crabinet) | Hardware |  | — | 8 |
| 031 | [Antsistor](#antsistor) | Hardware | pending | Transistant at Lv18 | 4 |
| 032 | [Transistant](#transistant) | Hardware |  | Siliqueen at Lv36 | 6 |
| 033 | [Siliqueen](#siliqueen) | Hardware |  | — | 8 |
| 034 | [Coolippo](#coolippo) | Hardware | pending | Coolapotamus at Lv28 | 4 |
| 035 | [Coolapotamus](#coolapotamus) | Hardware |  | — | 6 |
| 036 | [Dillodisk](#dillodisk) | Hardware | pending | Armadrive at Lv26 | 4 |
| 037 | [Armadrive](#armadrive) | Hardware |  | — | 6 |
| 038 | [Pasteslug](#pasteslug) | Hardware | pending | — | 6 |
| 039 | [Pixelsier](#pixelsier) | Hardware | pending | — | 6 |
| 040 | [Tieweaver](#tieweaver) | Hardware / Network | pending | — | 6 |
| 041 | [Spinode](#spinode) | Network | pending | Meshpider at Lv18 | 4 |
| 042 | [Meshpider](#meshpider) | Network |  | Arachnet at Lv34 | 6 |
| 043 | [Arachnet](#arachnet) | Network |  | — | 8 |
| 044 | [Calfiber](#calfiber) | Network | pending | Orcable at Lv30 | 5 |
| 045 | [Orcable](#orcable) | Network |  | — | 7 |
| 046 | [Proxkit](#proxkit) | Network | pending | Proxferret at Lv24 | 5 |
| 047 | [Proxferret](#proxferret) | Network |  | — | 7 |
| 048 | [Hummodem](#hummodem) | Network | pending | — | 6 |
| 049 | [Jellyband](#jellyband) | Network / Power | pending | — | 6 |
| 050 | [Murmuroute](#murmuroute) | Network |  | — | 6 |
| 051 | [Storkache](#storkache) | Cloud |  | — | 6 |
| 052 | [Fogfrog](#fogfrog) | Cloud |  | — | 5 |
| 053 | [Saasgull](#saasgull) | Cloud |  | — | 5 |
| 054 | [Llambda](#llambda) | Cloud |  | Serverllama at Lv24 | 4 |
| 055 | [Serverllama](#serverllama) | Cloud |  | — | 6 |
| 056 | [Pufflet](#pufflet) | Data |  | Bufferfish at Lv22 | 4 |
| 057 | [Bufferfish](#bufferfish) | Data |  | — | 6 |
| 058 | [Synclet](#synclet) | Data |  | Monarchive at Lv20 | 4 |
| 059 | [Monarchive](#monarchive) | Data / Cloud |  | — | 6 |
| 060 | [Ternlet](#ternlet) | Network |  | Migratern at Lv26 | 4 |
| 061 | [Migratern](#migratern) | Network / Data |  | — | 6 |

## Moves by Forgeling

### Pyrewall

No. 000 · Security / Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Cert Spark | Power | special | 40 | 100 | 30 | 10% Throttled |
| 1 | Firewall Up | Security | status | — | never misses | 20 | user Encryption +2 |
| 10 | Brick Wing | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 20 | Rate Limit | Network | status | — | 90 | 20 | Throttled |
| 30 | Ember Outage | Power | special | 90 | 100 | 15 | 10% Throttled |
| 40 | Burn Rule | Security | special | 90 | 100 | 10 | 30% Overheated |
| 50 | Ash Reboot | Power | status | — | never misses | 5 | heals 50% |
| 60 | Thermal Runaway | Hardware | special | 90 | 100 | 15 | 10% Overheated |

### Chipmunk

No. 001 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Heatsink Slam | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 6 | Cheek Flash | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 10 | Chassis Guard | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 13 | Twin Fans | Peripheral | physical | 35 | 100 | 30 | hits 2 times |

### Munkboard

No. 002 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Cheek Flash | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 1 | Heatsink Slam | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 10 | Chassis Guard | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 13 | Twin Fans | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 17 | Hotkey Macro | Software | special | 75 | 100 | 15 | — |
| 20 | Overclock | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 26 | Heat Pipe | Hardware | special | 90 | 100 | 15 | 10% Overheated |
| 31 | Hard Reset | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Mainmunk

No. 003 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Heatsink Slam | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 1 | Chassis Guard | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 13 | Twin Fans | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 20 | Overclock | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 26 | Heat Pipe | Hardware | special | 90 | 100 | 15 | 10% Overheated |
| 31 | Hard Reset | Hardware | physical | 100 | 100 | 15 | recoil 33% |
| 42 | Uptime Streak | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |

### Pingo

No. 004 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Ping | Network | special | 40 | 100 | 35 | — |
| 6 | Status LEDs | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 10 | Fast Ethernet | Network | physical | 40 | 100 | 30 | — |
| 13 | Bandwidth Hog | Network | status | — | never misses | 20 | user Bandwidth +2 |

### Pengwan

No. 005 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Status LEDs | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 1 | Ping | Network | special | 40 | 100 | 35 | — |
| 10 | Fast Ethernet | Network | physical | 40 | 100 | 30 | — |
| 13 | Bandwidth Hog | Network | status | — | never misses | 20 | user Bandwidth +2 |
| 17 | Tether | Mobile | special | 60 | 100 | 20 | — |
| 19 | Latency Spike | Network | status | — | 90 | 20 | Throttled |
| 27 | Packet Flood | Network | special | 90 | 100 | 10 | — |

### Gatewaddle

No. 006 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Ping | Network | special | 40 | 100 | 35 | — |
| 1 | Fast Ethernet | Network | physical | 40 | 100 | 30 | — |
| 13 | Bandwidth Hog | Network | status | — | never misses | 20 | user Bandwidth +2 |
| 19 | Latency Spike | Network | status | — | 90 | 20 | Throttled |
| 27 | Packet Flood | Network | special | 90 | 100 | 10 | — |
| 40 | Backbone Surge | Cloud | special | 70 | 100 | 15 | — |

### Glowbit

No. 007 · Software

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Code Injection | Software | special | 55 | 100 | 25 | heals 50% of damage |
| 10 | Infinite Loop | Software | status | — | 100 | 15 | Looping |
| 12 | Stack Trace | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |
| 13 | Patch Up | Software | status | — | never misses | 10 | heals 50% |

### Scriptfly

No. 008 · Software

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Cursor Blink | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 1 | Code Injection | Software | special | 55 | 100 | 25 | heals 50% of damage |
| 10 | Infinite Loop | Software | status | — | 100 | 15 | Looping |
| 13 | Patch Up | Software | status | — | never misses | 10 | heals 50% |
| 19 | Refactor | Software | physical | 80 | 100 | 15 | — |
| 27 | Stack Trace | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |

### Compilume

No. 009 · Software

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Code Injection | Software | special | 55 | 100 | 25 | heals 50% of damage |
| 1 | Infinite Loop | Software | status | — | 100 | 15 | Looping |
| 13 | Patch Up | Software | status | — | never misses | 10 | heals 50% |
| 19 | Refactor | Software | physical | 80 | 100 | 15 | — |
| 27 | Stack Trace | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |
| 40 | Sandbox | Security | status | — | never misses | 20 | user Encryption +2 |

### Wormby

No. 010 · Malware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Infect | Malware | status | — | 90 | 20 | Infected |
| 12 | Worm Burrow | Malware | physical | 70 | 100 | 20 | 20% Infected |
| 18 | Wriggle Rush | Peripheral | physical | 15 | 85 | 20 | hits 2–5 times |

### Wormhole

No. 011 · Malware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Infect | Malware | status | — | 90 | 20 | Infected |
| 12 | Worm Burrow | Malware | physical | 70 | 100 | 20 | 20% Infected |
| 18 | Wriggle Rush | Peripheral | physical | 15 | 85 | 20 | hits 2–5 times |
| 26 | Backdoor | Malware | special | 50 | 100 | 20 | 30% foe Encryption -1 |
| 34 | Event Horizon | Cloud | special | 70 | 100 | 15 | — |

### Spigeon

No. 012 · Malware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 4 | Spam Blast | Malware | special | 20 | 90 | 20 | hits 2–5 times |
| 11 | Phish | Malware | special | 50 | 100 | 20 | 30% foe Encryption -1 |
| 17 | Junk Payload | Malware | status | — | 90 | 20 | Infected |

### Botgeon

No. 013 · Malware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Spam Blast | Malware | special | 20 | 90 | 20 | hits 2–5 times |
| 11 | Phish | Malware | special | 50 | 100 | 20 | 30% foe Encryption -1 |
| 17 | Junk Payload | Malware | status | — | 90 | 20 | Infected |
| 28 | Data Dump | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |

### Cablesnake

No. 014 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Line Strike | Network | physical | 40 | 100 | 30 | — |
| 9 | Tracert | Network | special | 40 | 100 | 35 | — |
| 12 | Tangle | Network | status | — | 90 | 20 | Throttled |

### Patchviper

No. 015 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Line Strike | Network | physical | 40 | 100 | 30 | — |
| 9 | Tracert | Network | special | 40 | 100 | 35 | — |
| 12 | Tangle | Network | status | — | 90 | 20 | Throttled |
| 24 | Crosstalk | Network | special | 90 | 100 | 10 | — |
| 30 | Shed Jacket | Network | status | — | never misses | 20 | user Bandwidth +2 |

### Floppit

No. 016 · Legacy

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Write Protect | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |
| 11 | Blue Screen | Legacy | special | 80 | 90 | 10 | 20% Hung |
| 17 | Disk Swap | Peripheral | physical | 35 | 100 | 30 | hits 2 times |

### Ziphare

No. 017 · Legacy

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Write Protect | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |
| 11 | Blue Screen | Legacy | special | 80 | 90 | 10 | 20% Hung |
| 17 | Disk Swap | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 25 | Bit Rot | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |

### Discohare

No. 018 · Legacy

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Write Protect | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |
| 1 | Blue Screen | Legacy | special | 80 | 90 | 10 | 20% Hung |
| 17 | Disk Swap | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 25 | Bit Rot | Data | special | 65 | 100 | 20 | 10% foe Compute -1 |
| 35 | Read-Only | Security | status | — | never misses | 20 | user Encryption +2 |

### Dustbunny

No. 019 · Peripheral

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 4 | Dust Cloud | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 9 | Double Click | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 15 | Keyboard Smash | Peripheral | physical | 15 | 85 | 20 | hits 2–5 times |

### Fanbat

No. 020 · Hardware / Power

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Static Zap | Power | special | 40 | 100 | 30 | 10% Throttled |
| 10 | Fan Blade | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 16 | Airflow | Network | status | — | never misses | 20 | user Bandwidth +2 |
| 22 | Brownout | Power | special | 90 | 100 | 15 | 10% Throttled |
| 28 | Sleep Mode | Power | status | — | 75 | 15 | Standby |

### Ramster

No. 021 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Wheel Slam | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 8 | DIMM Pair | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 12 | Turbo Wheel | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 18 | Memory Wipe | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Servurtle

No. 022 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Shell Rack | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 8 | Rack Ram | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 12 | Hot Swap | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |
| 15 | Hot Aisle | Hardware | special | 90 | 100 | 15 | 10% Overheated |
| 22 | Cold Boot | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Captchat

No. 023 · Security

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Checkbox Swipe | Security | physical | 40 | 100 | 30 | — |
| 11 | Distorted Text | Security | special | 55 | 95 | 20 | 30% foe accuracy -1 |
| 17 | Prove You're Human | Security | status | — | 75 | 15 | Looping |
| 24 | Image Grid | Security | special | 75 | 90 | 10 | — |

### Phishgill

No. 024 · Malware / Data

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 4 | Lure Link | Malware | special | 45 | 100 | 25 | 10% Infected |
| 9 | Fake Login | Data | status | — | 100 | 20 | foe Encryption -2 |
| 15 | Credential Harvest | Data | special | 60 | 95 | 15 | heals 50% of damage |
| 22 | Spoofed Sender | Malware | special | 75 | 90 | 10 | — |

### Cumulonimbyte

No. 025 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Data Drizzle | Cloud | special | 20 | 100 | 25 | hits 2–4 times |
| 10 | Fleece Fog | Cloud | status | — | never misses | 20 | user evasion +1 |
| 16 | Static Wool | Power | special | 50 | 100 | 20 | 30% Throttled |
| 23 | Downpour Sync | Cloud | special | 80 | 90 | 10 | — |

### Clawptop

No. 028 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Case Hide | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 6 | Lid Slam | Hardware | physical | 60 | 100 | 25 | 20% foe Hardening -1 |
| 10 | Pincer Press | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 15 | Turbo Boost | Hardware | status | — | never misses | 20 | user Throughput +2 |

### Deskclaw

No. 029 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Case Hide | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 6 | Lid Slam | Hardware | physical | 60 | 100 | 25 | 20% foe Hardening -1 |
| 10 | Pincer Press | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 15 | Turbo Boost | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 20 | Power Cycle | Power | special | 70 | 100 | 15 | 20% Throttled |
| 28 | Factory Reset | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Crabinet

No. 030 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Case Hide | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 6 | Lid Slam | Hardware | physical | 60 | 100 | 25 | 20% foe Hardening -1 |
| 10 | Pincer Press | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 15 | Turbo Boost | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 20 | Power Cycle | Power | special | 70 | 100 | 15 | 20% Throttled |
| 28 | Factory Reset | Hardware | physical | 100 | 100 | 15 | recoil 33% |
| 38 | Thermal Exhaust | Hardware | special | 100 | 90 | 10 | 20% Overheated |

### Antsistor

No. 031 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Switch On | Power | special | 40 | 100 | 30 | — |
| 5 | Bit Flip | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 12 | Mandible Clamp | Hardware | physical | 60 | 100 | 25 | 10% Overheated |

### Transistant

No. 032 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Switch On | Power | special | 40 | 100 | 30 | — |
| 5 | Bit Flip | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 12 | Mandible Clamp | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 18 | Logic Gate | Hardware | special | 65 | 100 | 20 | 20% foe Compute -1 |
| 24 | Swarm Clock | Hardware | status | — | never misses | 20 | user Throughput +2 |

### Siliqueen

No. 033 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Switch On | Power | special | 40 | 100 | 30 | — |
| 5 | Bit Flip | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 12 | Mandible Clamp | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 18 | Logic Gate | Hardware | special | 65 | 100 | 20 | 20% foe Compute -1 |
| 24 | Swarm Clock | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 36 | Fab Line | Hardware | physical | 25 | 90 | 15 | hits 2–5 times |
| 44 | Solder Bite | Hardware | special | 90 | 100 | 15 | 10% Overheated |

### Coolippo

No. 034 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 6 | Coolant Spray | Hardware | special | 45 | 100 | 30 | 30% foe Bandwidth -1 |
| 10 | Thick Hide | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 14 | Belly Flop | Hardware | physical | 60 | 100 | 25 | 10% Overheated |

### Coolapotamus

No. 035 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 6 | Coolant Spray | Hardware | special | 45 | 100 | 30 | 30% foe Bandwidth -1 |
| 10 | Thick Hide | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 14 | Belly Flop | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 28 | Thermal Flood | Hardware | special | 90 | 100 | 10 | — |
| 34 | Pump Surge | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Dillodisk

No. 036 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Spin Up | Hardware | physical | 40 | 100 | 30 | user Bandwidth +1 |
| 9 | Roll Up | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 13 | Defrag | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |

### Armadrive

No. 037 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Spin Up | Hardware | physical | 40 | 100 | 30 | user Bandwidth +1 |
| 9 | Roll Up | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 13 | Defrag | Legacy | status | — | never misses | 20 | user Hardening +1, Encryption +1 |
| 18 | Platter Roll | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 30 | Head Crash | Hardware | physical | 100 | 100 | 15 | recoil 33% |

### Pasteslug

No. 038 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 5 | Overapply | Hardware | status | — | 90 | 20 | foe Bandwidth -2 |
| 9 | Paste Coat | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 14 | Thermal Smear | Hardware | physical | 60 | 100 | 25 | 10% Overheated |
| 20 | Reapply | Software | status | — | never misses | 10 | heals 50% |
| 27 | Hot Trail | Hardware | special | 90 | 100 | 15 | 10% Overheated |

### Pixelsier

No. 039 · Hardware

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Screen Glare | Peripheral | status | — | 100 | 20 | foe accuracy -1 |
| 9 | Double Buffer | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 12 | Render | Software | special | 75 | 100 | 15 | 20% foe accuracy -1 |
| 16 | Boost Clock | Hardware | status | — | never misses | 20 | user Throughput +2 |
| 24 | Ray Trace | Hardware | special | 90 | 100 | 15 | 10% Overheated |

### Tieweaver

No. 040 · Hardware / Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Chirp | Network | special | 40 | 100 | 35 | — |
| 7 | Bundle Up | Network | physical | 55 | 95 | 20 | 30% Throttled |
| 11 | Zip Tie | Network | physical | 40 | 100 | 30 | — |
| 15 | Nest Weave | Hardware | status | — | never misses | 30 | user Hardening +1 |
| 26 | Cable Storm | Network | special | 90 | 100 | 10 | — |

### Spinode

No. 041 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Node Pulse | Network | special | 40 | 100 | 35 | — |
| 8 | Sticky Silk | Network | status | — | 90 | 20 | Throttled |
| 12 | Silk Dash | Network | physical | 40 | 100 | 30 | — |

### Meshpider

No. 042 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Node Pulse | Network | special | 40 | 100 | 35 | — |
| 8 | Sticky Silk | Network | status | — | 90 | 20 | Throttled |
| 12 | Silk Dash | Network | physical | 40 | 100 | 30 | — |
| 18 | Web Mesh | Network | status | — | 95 | 20 | foe Bandwidth -2 |
| 26 | Mesh Flood | Network | special | 90 | 100 | 10 | — |

### Arachnet

No. 043 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Node Pulse | Network | special | 40 | 100 | 35 | — |
| 8 | Sticky Silk | Network | status | — | 90 | 20 | Throttled |
| 12 | Silk Dash | Network | physical | 40 | 100 | 30 | — |
| 18 | Web Mesh | Network | status | — | 95 | 20 | foe Bandwidth -2 |
| 26 | Mesh Flood | Network | special | 90 | 100 | 10 | — |
| 34 | World Wide Web | Network | special | 95 | 90 | 10 | 20% Throttled |
| 42 | Web Cache | Network | status | — | never misses | 20 | user Bandwidth +2 |

### Calfiber

No. 044 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Sonar | Network | special | 40 | 100 | 35 | — |
| 7 | Fiber Spout | Network | special | 55 | 100 | 25 | 20% foe Hardening -1 |
| 12 | Whale Song | Network | status | — | 90 | 20 | Throttled |
| 16 | Breach | Network | physical | 40 | 100 | 30 | — |

### Orcable

No. 045 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Sonar | Network | special | 40 | 100 | 35 | — |
| 7 | Fiber Spout | Network | special | 55 | 100 | 25 | 20% foe Hardening -1 |
| 12 | Whale Song | Network | status | — | 90 | 20 | Throttled |
| 16 | Breach | Network | physical | 40 | 100 | 30 | — |
| 30 | Undersea Cable | Network | physical | 85 | 100 | 10 | — |
| 36 | Light Wave | Network | special | 90 | 100 | 10 | — |

### Proxkit

No. 046 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Quick Mask | Network | physical | 40 | 100 | 30 | — |
| 6 | Proxy Tunnel | Network | physical | 60 | 100 | 20 | user evasion +1 |
| 10 | Relay Hop | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 14 | Spoof | Network | status | — | 90 | 20 | Throttled |

### Proxferret

No. 047 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Quick Mask | Network | physical | 40 | 100 | 30 | — |
| 6 | Proxy Tunnel | Network | physical | 60 | 100 | 20 | user evasion +1 |
| 10 | Relay Hop | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 14 | Spoof | Network | status | — | 90 | 20 | Throttled |
| 24 | Burrow Cache | Network | status | — | never misses | 20 | user Bandwidth +2 |
| 30 | Onion Route | Network | special | 90 | 100 | 10 | — |

### Hummodem

No. 048 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Dial Tone | Network | special | 40 | 100 | 35 | — |
| 8 | Handshake | Network | special | 50 | 100 | 25 | user Bandwidth +1 |
| 13 | Baud Beat | Peripheral | physical | 35 | 100 | 30 | hits 2 times |
| 18 | Line Noise | Network | status | — | 90 | 20 | Throttled |
| 26 | Modem Screech | Network | special | 90 | 100 | 10 | — |

### Jellyband

No. 049 · Network / Power

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Static Pulse | Power | special | 40 | 100 | 30 | 10% Throttled |
| 9 | Signal Sting | Network | special | 55 | 100 | 20 | 30% foe accuracy -1 |
| 14 | Dead Spot | Network | status | — | 90 | 20 | Throttled |
| 19 | Signal Drift | Network | special | 55 | 100 | 25 | 20% foe Hardening -1 |
| 25 | Tentacle Surge | Power | special | 90 | 100 | 15 | 10% Throttled |

### Murmuroute

No. 050 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Chatter | Network | special | 40 | 100 | 35 | — |
| 10 | Swoop | Network | physical | 40 | 100 | 30 | — |
| 16 | Murmuration | Network | physical | 20 | 95 | 20 | hits 2–5 times |
| 22 | Flock Net | Network | status | — | 95 | 20 | foe Bandwidth -2 |
| 30 | Flock Storm | Network | special | 90 | 100 | 10 | — |

### Storkache

No. 051 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Bill Clack | Network | special | 40 | 100 | 35 | — |
| 18 | Express Drop | Network | physical | 40 | 100 | 30 | — |
| 24 | Special Delivery | Cloud | physical | 75 | 95 | 15 | — |
| 30 | Cloud Burst | Cloud | special | 70 | 100 | 15 | — |
| 36 | Cached Copy | Software | status | — | never misses | 10 | heals 50% |

### Fogfrog

No. 052 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Edge Hop | Cloud | physical | 40 | 100 | 35 | — |
| 8 | Fog Bank | Cloud | status | — | 100 | 20 | foe accuracy -1 |
| 14 | Bubble Sort | Data | special | 20 | 100 | 20 | hits 2–5 times |
| 26 | Edge Leap | Cloud | physical | 85 | 95 | 10 | — |

### Saasgull

No. 053 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Free Trial | Cloud | physical | 40 | 100 | 30 | — |
| 10 | Fry Snatch | Cloud | physical | 60 | 100 | 20 | heals 50% of damage |
| 16 | Price Hike | Cloud | status | — | never misses | 20 | user Throughput +2 |
| 28 | Surprise Invoice | Cloud | special | 85 | 90 | 10 | 20% Throttled |

### Llambda

No. 054 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Invoke | Cloud | special | 40 | 100 | 35 | — |
| 8 | Cold Start | Cloud | physical | 70 | 90 | 20 | — |
| 13 | Stateless | Cloud | status | — | never misses | 20 | user Compute +1, Encryption +1 |

### Serverllama

No. 055 · Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Invoke | Cloud | special | 40 | 100 | 35 | — |
| 8 | Cold Start | Cloud | physical | 70 | 90 | 20 | — |
| 13 | Stateless | Cloud | status | — | never misses | 20 | user Compute +1, Encryption +1 |
| 24 | Timeout | Cloud | special | 90 | 100 | 10 | 20% Hung |
| 32 | Auto Scale | Cloud | status | — | never misses | 15 | user Throughput +1, Bandwidth +1 |

### Pufflet

No. 056 · Data

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Packet Bubble | Data | special | 40 | 100 | 35 | — |
| 7 | Puff Up | Data | status | — | never misses | 20 | user Hardening +2 |
| 12 | Spine Check | Data | physical | 60 | 100 | 25 | 20% foe Hardening -1 |

### Bufferfish

No. 057 · Data

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Packet Bubble | Data | special | 40 | 100 | 35 | — |
| 7 | Puff Up | Data | status | — | never misses | 20 | user Hardening +2 |
| 12 | Spine Check | Data | physical | 60 | 100 | 25 | 20% foe Hardening -1 |
| 22 | Buffer Overflow | Data | special | 110 | 90 | 5 | recoil 25% |
| 30 | Memory Leak | Data | special | 80 | 100 | 10 | 30% foe Hardening -1 |

### Synclet

No. 058 · Data

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Sync Spin | Data | special | 40 | 100 | 35 | — |
| 6 | Delta Nibble | Data | physical | 40 | 100 | 30 | — |
| 11 | Conflicted Copy | Data | status | — | 90 | 15 | Looping |

### Monarchive

No. 059 · Data / Cloud

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Sync Spin | Data | special | 40 | 100 | 35 | — |
| 6 | Delta Nibble | Data | physical | 40 | 100 | 30 | — |
| 11 | Conflicted Copy | Data | status | — | 90 | 15 | Looping |
| 20 | Cold Storage | Data | status | — | never misses | 15 | user Hardening +1, Encryption +1 |
| 28 | Archive Gust | Cloud | special | 85 | 100 | 10 | — |

### Ternlet

No. 060 · Network

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Copy Peck | Network | physical | 40 | 100 | 35 | — |
| 9 | Duplicate | Network | special | 30 | 100 | 20 | hits 2 times |
| 14 | Mirror Set | Network | status | — | never misses | 20 | user evasion +1, Hardening +1 |

### Migratern

No. 061 · Network / Data

| Lv | Move | Type | Kind | Power | Acc | PP | Effect |
|---|---|---|---|---|---|---|---|
| 1 | Bump | Peripheral | physical | 40 | 100 | 35 | — |
| 1 | Copy Peck | Network | physical | 40 | 100 | 35 | — |
| 9 | Duplicate | Network | special | 30 | 100 | 20 | hits 2 times |
| 14 | Mirror Set | Network | status | — | never misses | 20 | user evasion +1, Hardening +1 |
| 26 | Great Migration | Network | special | 90 | 100 | 10 | 10% Throttled |
| 34 | Jet Lag | Network | status | — | 90 | 15 | Standby |

## Every move and who learns it

| Move | Type | Kind | Power | Effect | Learned by |
|---|---|---|---|---|---|
| Bump | Peripheral | physical | 40 | — | Chipmunk, Munkboard, Mainmunk, Pingo, Pengwan, Gatewaddle, Glowbit, Scriptfly, Compilume, Wormby, Wormhole, Spigeon, Botgeon, Cablesnake, Patchviper, Floppit, Ziphare, Discohare, Dustbunny, Fanbat, Ramster, Servurtle, Captchat, Phishgill, Cumulonimbyte, Clawptop, Deskclaw, Crabinet, Antsistor, Transistant, Siliqueen, Coolippo, Coolapotamus, Dillodisk, Armadrive, Pasteslug, Pixelsier, Tieweaver, Spinode, Meshpider, Arachnet, Calfiber, Orcable, Proxkit, Proxferret, Hummodem, Jellyband, Murmuroute, Storkache, Fogfrog, Saasgull, Llambda, Serverllama, Pufflet, Bufferfish, Synclet, Monarchive, Ternlet, Migratern (59) |
| Bandwidth Hog | Network | status | — | user Bandwidth +2 | Pingo, Pengwan, Gatewaddle (3) |
| Bit Flip | Peripheral | physical | 35 | hits 2 times | Antsistor, Transistant, Siliqueen (3) |
| Blue Screen | Legacy | special | 80 | 20% Hung | Floppit, Ziphare, Discohare (3) |
| Case Hide | Hardware | status | — | user Hardening +1 | Clawptop, Deskclaw, Crabinet (3) |
| Chassis Guard | Hardware | status | — | user Hardening +1 | Chipmunk, Munkboard, Mainmunk (3) |
| Code Injection | Software | special | 55 | heals 50% of damage | Glowbit, Scriptfly, Compilume (3) |
| Disk Swap | Peripheral | physical | 35 | hits 2 times | Floppit, Ziphare, Discohare (3) |
| Fast Ethernet | Network | physical | 40 | — | Pingo, Pengwan, Gatewaddle (3) |
| Heatsink Slam | Hardware | physical | 60 | 10% Overheated | Chipmunk, Munkboard, Mainmunk (3) |
| Infinite Loop | Software | status | — | Looping | Glowbit, Scriptfly, Compilume (3) |
| Lid Slam | Hardware | physical | 60 | 20% foe Hardening -1 | Clawptop, Deskclaw, Crabinet (3) |
| Mandible Clamp | Hardware | physical | 60 | 10% Overheated | Antsistor, Transistant, Siliqueen (3) |
| Node Pulse | Network | special | 40 | — | Spinode, Meshpider, Arachnet (3) |
| Patch Up | Software | status | — | heals 50% | Glowbit, Scriptfly, Compilume (3) |
| Pincer Press | Hardware | physical | 60 | 10% Overheated | Clawptop, Deskclaw, Crabinet (3) |
| Ping | Network | special | 40 | — | Pingo, Pengwan, Gatewaddle (3) |
| Silk Dash | Network | physical | 40 | — | Spinode, Meshpider, Arachnet (3) |
| Stack Trace | Data | special | 65 | 10% foe Compute -1 | Glowbit, Scriptfly, Compilume (3) |
| Sticky Silk | Network | status | — | Throttled | Spinode, Meshpider, Arachnet (3) |
| Switch On | Power | special | 40 | — | Antsistor, Transistant, Siliqueen (3) |
| Turbo Boost | Hardware | status | — | user Throughput +2 | Clawptop, Deskclaw, Crabinet (3) |
| Twin Fans | Peripheral | physical | 35 | hits 2 times | Chipmunk, Munkboard, Mainmunk (3) |
| Write Protect | Legacy | status | — | user Hardening +1, Encryption +1 | Floppit, Ziphare, Discohare (3) |
| Belly Flop | Hardware | physical | 60 | 10% Overheated | Coolippo, Coolapotamus (2) |
| Bit Rot | Data | special | 65 | 10% foe Compute -1 | Ziphare, Discohare (2) |
| Breach | Network | physical | 40 | — | Calfiber, Orcable (2) |
| Cheek Flash | Peripheral | status | — | foe accuracy -1 | Chipmunk, Munkboard (2) |
| Cold Start | Cloud | physical | 70 | — | Llambda, Serverllama (2) |
| Conflicted Copy | Data | status | — | Looping | Synclet, Monarchive (2) |
| Coolant Spray | Hardware | special | 45 | 30% foe Bandwidth -1 | Coolippo, Coolapotamus (2) |
| Copy Peck | Network | physical | 40 | — | Ternlet, Migratern (2) |
| Defrag | Legacy | status | — | user Hardening +1, Encryption +1 | Dillodisk, Armadrive (2) |
| Delta Nibble | Data | physical | 40 | — | Synclet, Monarchive (2) |
| Duplicate | Network | special | 30 | hits 2 times | Ternlet, Migratern (2) |
| Factory Reset | Hardware | physical | 100 | recoil 33% | Deskclaw, Crabinet (2) |
| Fiber Spout | Network | special | 55 | 20% foe Hardening -1 | Calfiber, Orcable (2) |
| Hard Reset | Hardware | physical | 100 | recoil 33% | Munkboard, Mainmunk (2) |
| Heat Pipe | Hardware | special | 90 | 10% Overheated | Munkboard, Mainmunk (2) |
| Infect | Malware | status | — | Infected | Wormby, Wormhole (2) |
| Invoke | Cloud | special | 40 | — | Llambda, Serverllama (2) |
| Junk Payload | Malware | status | — | Infected | Spigeon, Botgeon (2) |
| Latency Spike | Network | status | — | Throttled | Pengwan, Gatewaddle (2) |
| Line Strike | Network | physical | 40 | — | Cablesnake, Patchviper (2) |
| Logic Gate | Hardware | special | 65 | 20% foe Compute -1 | Transistant, Siliqueen (2) |
| Mesh Flood | Network | special | 90 | — | Meshpider, Arachnet (2) |
| Mirror Set | Network | status | — | user evasion +1, Hardening +1 | Ternlet, Migratern (2) |
| Overclock | Hardware | status | — | user Throughput +2 | Munkboard, Mainmunk (2) |
| Packet Bubble | Data | special | 40 | — | Pufflet, Bufferfish (2) |
| Packet Flood | Network | special | 90 | — | Pengwan, Gatewaddle (2) |
| Phish | Malware | special | 50 | 30% foe Encryption -1 | Spigeon, Botgeon (2) |
| Power Cycle | Power | special | 70 | 20% Throttled | Deskclaw, Crabinet (2) |
| Proxy Tunnel | Network | physical | 60 | user evasion +1 | Proxkit, Proxferret (2) |
| Puff Up | Data | status | — | user Hardening +2 | Pufflet, Bufferfish (2) |
| Quick Mask | Network | physical | 40 | — | Proxkit, Proxferret (2) |
| Refactor | Software | physical | 80 | — | Scriptfly, Compilume (2) |
| Relay Hop | Peripheral | physical | 35 | hits 2 times | Proxkit, Proxferret (2) |
| Roll Up | Hardware | status | — | user Hardening +1 | Dillodisk, Armadrive (2) |
| Sonar | Network | special | 40 | — | Calfiber, Orcable (2) |
| Spam Blast | Malware | special | 20 | hits 2–5 times | Spigeon, Botgeon (2) |
| Spin Up | Hardware | physical | 40 | user Bandwidth +1 | Dillodisk, Armadrive (2) |
| Spine Check | Data | physical | 60 | 20% foe Hardening -1 | Pufflet, Bufferfish (2) |
| Spoof | Network | status | — | Throttled | Proxkit, Proxferret (2) |
| Stateless | Cloud | status | — | user Compute +1, Encryption +1 | Llambda, Serverllama (2) |
| Status LEDs | Peripheral | status | — | foe accuracy -1 | Pingo, Pengwan (2) |
| Swarm Clock | Hardware | status | — | user Throughput +2 | Transistant, Siliqueen (2) |
| Sync Spin | Data | special | 40 | — | Synclet, Monarchive (2) |
| Tangle | Network | status | — | Throttled | Cablesnake, Patchviper (2) |
| Thick Hide | Hardware | status | — | user Hardening +1 | Coolippo, Coolapotamus (2) |
| Tracert | Network | special | 40 | — | Cablesnake, Patchviper (2) |
| Web Mesh | Network | status | — | foe Bandwidth -2 | Meshpider, Arachnet (2) |
| Whale Song | Network | status | — | Throttled | Calfiber, Orcable (2) |
| Worm Burrow | Malware | physical | 70 | 20% Infected | Wormby, Wormhole (2) |
| Wriggle Rush | Peripheral | physical | 15 | hits 2–5 times | Wormby, Wormhole (2) |
| Airflow | Network | status | — | user Bandwidth +2 | Fanbat (1) |
| Archive Gust | Cloud | special | 85 | — | Monarchive (1) |
| Ash Reboot | Power | status | — | heals 50% | Pyrewall (1) |
| Auto Scale | Cloud | status | — | user Throughput +1, Bandwidth +1 | Serverllama (1) |
| Backbone Surge | Cloud | special | 70 | — | Gatewaddle (1) |
| Backdoor | Malware | special | 50 | 30% foe Encryption -1 | Wormhole (1) |
| Baud Beat | Peripheral | physical | 35 | hits 2 times | Hummodem (1) |
| Bill Clack | Network | special | 40 | — | Storkache (1) |
| Boost Clock | Hardware | status | — | user Throughput +2 | Pixelsier (1) |
| Brick Wing | Hardware | physical | 60 | 10% Overheated | Pyrewall (1) |
| Brownout | Power | special | 90 | 10% Throttled | Fanbat (1) |
| Bubble Sort | Data | special | 20 | hits 2–5 times | Fogfrog (1) |
| Buffer Overflow | Data | special | 110 | recoil 25% | Bufferfish (1) |
| Bundle Up | Network | physical | 55 | 30% Throttled | Tieweaver (1) |
| Burn Rule | Security | special | 90 | 30% Overheated | Pyrewall (1) |
| Burrow Cache | Network | status | — | user Bandwidth +2 | Proxferret (1) |
| Cable Storm | Network | special | 90 | — | Tieweaver (1) |
| Cached Copy | Software | status | — | heals 50% | Storkache (1) |
| Cert Spark | Power | special | 40 | 10% Throttled | Pyrewall (1) |
| Chatter | Network | special | 40 | — | Murmuroute (1) |
| Checkbox Swipe | Security | physical | 40 | — | Captchat (1) |
| Chirp | Network | special | 40 | — | Tieweaver (1) |
| Cloud Burst | Cloud | special | 70 | — | Storkache (1) |
| Cold Boot | Hardware | physical | 100 | recoil 33% | Servurtle (1) |
| Cold Storage | Data | status | — | user Hardening +1, Encryption +1 | Monarchive (1) |
| Credential Harvest | Data | special | 60 | heals 50% of damage | Phishgill (1) |
| Crosstalk | Network | special | 90 | — | Patchviper (1) |
| Cursor Blink | Peripheral | status | — | foe accuracy -1 | Scriptfly (1) |
| DIMM Pair | Peripheral | physical | 35 | hits 2 times | Ramster (1) |
| Data Drizzle | Cloud | special | 20 | hits 2–4 times | Cumulonimbyte (1) |
| Data Dump | Data | special | 65 | 10% foe Compute -1 | Botgeon (1) |
| Dead Spot | Network | status | — | Throttled | Jellyband (1) |
| Dial Tone | Network | special | 40 | — | Hummodem (1) |
| Distorted Text | Security | special | 55 | 30% foe accuracy -1 | Captchat (1) |
| Double Buffer | Peripheral | physical | 35 | hits 2 times | Pixelsier (1) |
| Double Click | Peripheral | physical | 35 | hits 2 times | Dustbunny (1) |
| Downpour Sync | Cloud | special | 80 | — | Cumulonimbyte (1) |
| Dust Cloud | Peripheral | status | — | foe accuracy -1 | Dustbunny (1) |
| Edge Hop | Cloud | physical | 40 | — | Fogfrog (1) |
| Edge Leap | Cloud | physical | 85 | — | Fogfrog (1) |
| Ember Outage | Power | special | 90 | 10% Throttled | Pyrewall (1) |
| Event Horizon | Cloud | special | 70 | — | Wormhole (1) |
| Express Drop | Network | physical | 40 | — | Storkache (1) |
| Fab Line | Hardware | physical | 25 | hits 2–5 times | Siliqueen (1) |
| Fake Login | Data | status | — | foe Encryption -2 | Phishgill (1) |
| Fan Blade | Hardware | physical | 60 | 10% Overheated | Fanbat (1) |
| Firewall Up | Security | status | — | user Encryption +2 | Pyrewall (1) |
| Fleece Fog | Cloud | status | — | user evasion +1 | Cumulonimbyte (1) |
| Flock Net | Network | status | — | foe Bandwidth -2 | Murmuroute (1) |
| Flock Storm | Network | special | 90 | — | Murmuroute (1) |
| Fog Bank | Cloud | status | — | foe accuracy -1 | Fogfrog (1) |
| Free Trial | Cloud | physical | 40 | — | Saasgull (1) |
| Fry Snatch | Cloud | physical | 60 | heals 50% of damage | Saasgull (1) |
| Great Migration | Network | special | 90 | 10% Throttled | Migratern (1) |
| Handshake | Network | special | 50 | user Bandwidth +1 | Hummodem (1) |
| Head Crash | Hardware | physical | 100 | recoil 33% | Armadrive (1) |
| Hot Aisle | Hardware | special | 90 | 10% Overheated | Servurtle (1) |
| Hot Swap | Legacy | status | — | user Hardening +1, Encryption +1 | Servurtle (1) |
| Hot Trail | Hardware | special | 90 | 10% Overheated | Pasteslug (1) |
| Hotkey Macro | Software | special | 75 | — | Munkboard (1) |
| Image Grid | Security | special | 75 | — | Captchat (1) |
| Jet Lag | Network | status | — | Standby | Migratern (1) |
| Keyboard Smash | Peripheral | physical | 15 | hits 2–5 times | Dustbunny (1) |
| Light Wave | Network | special | 90 | — | Orcable (1) |
| Line Noise | Network | status | — | Throttled | Hummodem (1) |
| Lure Link | Malware | special | 45 | 10% Infected | Phishgill (1) |
| Memory Leak | Data | special | 80 | 30% foe Hardening -1 | Bufferfish (1) |
| Memory Wipe | Hardware | physical | 100 | recoil 33% | Ramster (1) |
| Modem Screech | Network | special | 90 | — | Hummodem (1) |
| Murmuration | Network | physical | 20 | hits 2–5 times | Murmuroute (1) |
| Nest Weave | Hardware | status | — | user Hardening +1 | Tieweaver (1) |
| Onion Route | Network | special | 90 | — | Proxferret (1) |
| Overapply | Hardware | status | — | foe Bandwidth -2 | Pasteslug (1) |
| Paste Coat | Hardware | status | — | user Hardening +1 | Pasteslug (1) |
| Platter Roll | Hardware | physical | 60 | 10% Overheated | Armadrive (1) |
| Price Hike | Cloud | status | — | user Throughput +2 | Saasgull (1) |
| Prove You're Human | Security | status | — | Looping | Captchat (1) |
| Pump Surge | Hardware | physical | 100 | recoil 33% | Coolapotamus (1) |
| Rack Ram | Hardware | physical | 60 | 10% Overheated | Servurtle (1) |
| Rate Limit | Network | status | — | Throttled | Pyrewall (1) |
| Ray Trace | Hardware | special | 90 | 10% Overheated | Pixelsier (1) |
| Read-Only | Security | status | — | user Encryption +2 | Discohare (1) |
| Reapply | Software | status | — | heals 50% | Pasteslug (1) |
| Render | Software | special | 75 | 20% foe accuracy -1 | Pixelsier (1) |
| Sandbox | Security | status | — | user Encryption +2 | Compilume (1) |
| Screen Glare | Peripheral | status | — | foe accuracy -1 | Pixelsier (1) |
| Shed Jacket | Network | status | — | user Bandwidth +2 | Patchviper (1) |
| Shell Rack | Hardware | status | — | user Hardening +1 | Servurtle (1) |
| Signal Drift | Network | special | 55 | 20% foe Hardening -1 | Jellyband (1) |
| Signal Sting | Network | special | 55 | 30% foe accuracy -1 | Jellyband (1) |
| Sleep Mode | Power | status | — | Standby | Fanbat (1) |
| Solder Bite | Hardware | special | 90 | 10% Overheated | Siliqueen (1) |
| Special Delivery | Cloud | physical | 75 | — | Storkache (1) |
| Spoofed Sender | Malware | special | 75 | — | Phishgill (1) |
| Static Pulse | Power | special | 40 | 10% Throttled | Jellyband (1) |
| Static Wool | Power | special | 50 | 30% Throttled | Cumulonimbyte (1) |
| Static Zap | Power | special | 40 | 10% Throttled | Fanbat (1) |
| Surprise Invoice | Cloud | special | 85 | 20% Throttled | Saasgull (1) |
| Swoop | Network | physical | 40 | — | Murmuroute (1) |
| Tentacle Surge | Power | special | 90 | 10% Throttled | Jellyband (1) |
| Tether | Mobile | special | 60 | — | Pengwan (1) |
| Thermal Exhaust | Hardware | special | 100 | 20% Overheated | Crabinet (1) |
| Thermal Flood | Hardware | special | 90 | — | Coolapotamus (1) |
| Thermal Runaway | Hardware | special | 90 | 10% Overheated | Pyrewall (1) |
| Thermal Smear | Hardware | physical | 60 | 10% Overheated | Pasteslug (1) |
| Timeout | Cloud | special | 90 | 20% Hung | Serverllama (1) |
| Turbo Wheel | Hardware | status | — | user Throughput +2 | Ramster (1) |
| Undersea Cable | Network | physical | 85 | — | Orcable (1) |
| Uptime Streak | Legacy | status | — | user Hardening +1, Encryption +1 | Mainmunk (1) |
| Web Cache | Network | status | — | user Bandwidth +2 | Arachnet (1) |
| Wheel Slam | Hardware | physical | 60 | 10% Overheated | Ramster (1) |
| World Wide Web | Network | special | 95 | 20% Throttled | Arachnet (1) |
| Zip Tie | Network | physical | 40 | — | Tieweaver (1) |
| Force Quit | None | physical | 50 | recoil 25% | nobody (special case) (0) |

## Plain-damage moves (no extra effect)

Archive Gust, Backbone Surge, Bill Clack, Breach, Bump, Cable Storm, Chatter, Checkbox Swipe, Chirp, Cloud Burst, Cold Start, Copy Peck, Crosstalk, Delta Nibble, Dial Tone, Downpour Sync, Edge Hop, Edge Leap, Event Horizon, Express Drop, Fast Ethernet, Flock Storm, Free Trial, Hotkey Macro, Image Grid, Invoke, Light Wave, Line Strike, Mesh Flood, Modem Screech, Node Pulse, Onion Route, Packet Bubble, Packet Flood, Ping, Quick Mask, Refactor, Silk Dash, Sonar, Special Delivery, Spoofed Sender, Switch On, Swoop, Sync Spin, Tether, Thermal Flood, Tracert, Undersea Cable, Zip Tie
