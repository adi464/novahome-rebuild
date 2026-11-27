# Day 7 - Agentforce architecture

Date: Fri 27 Nov 2026 (workbook Day 7)
Agent: NovaHome FAQ Agent (Version 1)

## Learn
- Agent = role + Agent-Level (system) instructions + subagents.
- Subagent (formerly topic) = a job area with a description (used by the router to pick it),
  its own reasoning instructions and the actions it may use.
- Action = a tool the agent can call (Flow, Apex, prompt template, API); its input/output
  descriptions tell the LLM what to pass and what comes back.
- Atlas reasoning engine: router picks a subagent -> reasons -> calls actions -> answers.
- Variables and channels hold context and connect the agent to where people talk to it.

## Hands-on
1. Flow "Get Store Hours" (Get_Store_Hours, autolaunched): input City, output StoreHours,
   formula HoursForCity (Pune / Mumbai / Bengaluru, otherwise a list of cities).
   Debug: City = Pune -> "Mon-Sat 10:00 AM - 9:00 PM, Sun 11:00 AM - 7:00 PM". Activated.
2. Subagent "Store Hours": description "Answers questions about NovaHome store opening hours
   and store locations in Pune, Mumbai and Bengaluru."
   Instruction: ask for the city if missing, call Get Store Hours, answer in one short sentence.
3. Action "Get Store Hours" (Flow): City required input; StoreHours output shown in conversation.
4. Flow retrieved into Git: force-app/main/default/flows/Get_Store_Hours.flow-meta.xml

## Preview + trace
Question: "What time does your Pune store close on Sunday?"
Trace: Input -> Subagent: Store Hours -> Available actions: 2 -> Action: Get Store Hours
(City = "Pune") -> answer "closes at 7:00 PM on Sunday". Correct, 2.12 s.

## What I learned
- The router chose the new subagent from its description alone - descriptions matter.
- A small deterministic Flow gives exact answers; the LLM only decides when to call it.
- The trace shows every step (subagent, available actions, action call, timing), which is
  how you debug an agent.

Evidence: docs/screenshots/day07/ (key: d07-11-trace-subagent-and-action.png)