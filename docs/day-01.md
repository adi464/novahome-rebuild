# Day 1 - Free Agentforce + Data 360 org 
 
Date: 25 Nov 2026 
Org: NovaHome Official (Developer Edition with Agentforce + Data 360) 
 
## What I did 
- Signed up for a Developer Edition org with Agentforce and Data 360. 
- Checked Einstein Setup: Turn on Einstein is On. 
- Checked Agentforce Agents: New Agent button is available, so Agentforce is ready. 
- Data Cloud Setup Home: instance is live and connected to the home org. 
- Permission sets: Prompt Template Manager and Data Cloud Architect are assigned. 
- Data Cloud Admin could not be assigned: the org has no Customer Data Platform licence. 
- Asked the Employee agent 3 questions. It said it cannot read account records yet (no action added). 
 
## Tools set up 
- Git configured with my name and email. 
- New repo novahome-rebuild created and pushed to GitHub. 
 
## What I learned 
- add puts a file in the tray; commit saves it in the diary; push sends it to GitHub. 

## Evidence (screenshots taken 27 Nov 2026, docs/screenshots/day01)
- d01-01: Einstein Setup - Turn on Einstein = On.
- d01-02: Agentforce Agents page - New Agent available. Banner: GPT-4o is retired in legacy agents in March 2027; the new Agentforce Builder is used from Day 4.
- d01-03: Data Cloud Setup Home - "Your Data Cloud instance is live and connected to your home org" (1 data space, 2 connections).
- d01-04: Data Cloud Architect assigned to Aditya Sharma.
- d01-05: Prompt Template Manager assigned to Aditya Sharma.
- d01-06: Data Cloud Admin assignment fails: "All Customer Data Platform permission set licenses are in use".
- d01-07 to d01-09: NovaHome Employee Agent answering 3 questions in Preview.
  The old agent from the first setup was deleted and a fresh one was created from the Employee template on 27 Nov (saved 5:59 PM).
- d01-10: Agents list - one NovaHome Employee Agent, created 27 Nov 2026 05:59 PM.

## Agent test (3 questions)
| Question | Subagent | Action | Result |
|---|---|---|---|
| How many accounts do we have? | General FAQ | Answer Questions with Knowledge - failed | Cannot access accounts; offers escalation |
| Show me the warranties that are still active. | General FAQ | Answer Questions with Knowledge - failed | Cannot retrieve warranties; offers escalation |
| What can you help me with? | General FAQ | none | Lists policies, procedures, troubleshooting, product info |

Why it cannot read records: the knowledge action has no data library assigned, and the agent has no record-lookup action yet.
Note: an earlier test routed question 3 to Off Topic; this time it went to General FAQ. The LLM router can choose differently between runs.
