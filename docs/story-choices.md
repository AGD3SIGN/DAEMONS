# Story choices (decided 2026-12-05)

**Decided 2026-12-05:** sysadmin **Walt Tapper**, vendor **SkyVault**, Ransom leader **Vance Lockwood**, insider **the
CISO**. The GDD, the story agent prompt and the hx_ story placeholders use these names. The other options stay below
for the record.

## 1. Names

Each name works on two layers: it sounds like a normal name to a kid, and an IT person gets the joke.

### The sysadmin `[SYSADMIN_NAME]` (never on screen; signs notes with initials)

| Option | Signs notes | Why it works |
| --- | --- | --- |
| **Walt Tapper** (recommended) | W.T. | "Tapper" = the guy who labels backup tapes; "Walt" sounds like "vault". Quiet, old-school, trustworthy. |
| Ray Darray | R.D. | Say it fast: RAID array. Funnier, a little sillier. |
| Gus Rootley | G.R. | Has root. Plain and friendly. |

### The cloud vendor `[VENDOR_NAME]`

| Option | Why it works |
| --- | --- |
| **SkyVault** (recommended) | Sells "safe storage in the sky", and is the one locking everyone's files. The irony lands for kids too. |
| CloudNine Managed Services | "Everything's on cloud nine!" while everything is on fire. Slogan: "Relax. It's handled." |
| Nimbus Solutions | Sounds exactly like a real enterprise vendor, which is the joke. |

### The Ransom leader `[RANSOM_LEADER]` (runs the vendor)

| Option | Why it works |
| --- | --- |
| **Vance Lockwood**, CEO of SkyVault (recommended) | Locks things. Smooth, smiling, always "circling back". Cartoony, never scary. |
| Rex Cryptor | Louder, more villain-y. Works if you want Ransom's menace a notch higher. |
| Cassidy Keyes | Holds the keys you have to buy back. Good if you want the leader to be a woman. |

## 2. Which C-Suite member is the insider `[INSIDER]`

The insider signed the vendor contract and laid off the sysadmin on purpose. They're unmasked during the HQ Tower
climb (Act 7). Here's how each choice plays:

| Insider | Why they'd do it | Twist strength | Notes |
| --- | --- | --- | --- |
| CFO | Cheaper contract, a kickback | Low | "Finance did it" is what players expect. Easy to write, little surprise. |
| CIO | Owns IT and vendor deals; managed the sysadmin | Medium | The most logical choice, so sharp players guess it early. |
| CTO | Loves buzzwords, wanted the "cloud-first" keynote | Medium | Great for comedy (synergy, roadmaps), weaker as a real threat. |
| **CISO** (recommended) | Quietly partnered with the vendor; sells the "recovery service" protection racket from inside | High | The head of security working with the ransomware crew is the biggest reveal, and IT players will laugh ("the CISO approved the exception"). |

**Why the CISO fits what's built:** at the Hexforge, the remote session pulls Pyrewall through Port 443 using
*Pyrewall's own certificate* ("Somebody is logging in with Pyrewall's own badge"). Only the security office can
issue or revoke that certificate. That's a clue players can find in Act 5 and only understand in Act 7.
Other clues to plant: the CISO's name on the SkyVault contract's "security review: APPROVED" stamp (Act 5), a
SecOps memo that delays the patch "pending executive review" (Act 6), and the CISO skipping the all-hands about the
outage (Act 4).

**Kept safe for all ages:** the reveal is a badge scan at the top-floor door that comes back
"SKYVAULT CONTRACTOR", not a scary unmasking. Building security walks them out, and Kevin replies-all about it.
