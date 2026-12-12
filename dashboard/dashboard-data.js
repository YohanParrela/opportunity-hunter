window.OH_DATA = {
  "execution_id": "oh_demo_2026-12-08_080000",
  "updated_at": "2026-12-08T08:04:12-03:00",
  "feedback_synced_at": "2026-12-08T08:04:12-03:00",
  "sync_status": "synced",
  "feedback_from_db": {
    "oh_demo_os_1": {
      "opportunity_id": "oh_demo_os_1",
      "vote": "up",
      "is_favorite": true,
      "is_viewed": true,
      "application_status": "none",
      "comment": "Great starter architecture for multi-agent apps",
      "updated_at": "2026-12-08T08:02:00-03:00"
    }
  },
  "metrics": { "collected": 13, "duplicate": 2, "rejected": 2, "approved": 9, "new": 9, "verified_links_pct": 100 },
  "agents": [
    {"name":"Atlas","role":"Supervisor","model":"Gemini","status":"ready","skills":["source-verification","opportunity-scoring","data-validation","error-recovery"]},
    {"name":"Scout","role":"Career and Freelance Intelligence","model":"Gemini","status":"ready","skills":["source-verification","error-recovery"]},
    {"name":"Pulse","role":"Tech Intelligence","model":"Gemini","status":"ready","skills":["source-verification"]},
    {"name":"Midas","role":"Business Intelligence","model":"Gemini","status":"ready","skills":["source-verification"]},
    {"name":"Forge","role":"Growth Intelligence","model":"Gemini","status":"ready","skills":["source-verification"]},
    {"name":"Nexus","role":"Data Intelligence","model":"Gemini","status":"ready","skills":["opportunity-scoring","data-validation"]}
  ],
  "preferences": {
    "profile": "Software Development Student, Full Stack, Remote",
    "stack": "TypeScript, Python, React, Next.js, NestJS, FastAPI, PostgreSQL, Docker, AWS",
    "interests": "AI engineering, multi-agent systems, automation, software architecture, SaaS",
    "location_priority": "Remote or configured local region",
    "min_priority_score": "75",
    "excluded_levels": "mid-level, senior, staff, tech lead"
  },
  "executions": [
    {"execution_id":"oh_demo_2026-12-08_080000","run_mode":"live","status":"ok","collected":13,"duplicate":2,"rejected":2,"approved":9,"new":9,"date":"2026-12-08 08:00"},
    {"execution_id":"oh_demo_2026-12-07_080000","run_mode":"live","status":"ok","collected":10,"duplicate":1,"rejected":2,"approved":7,"new":7,"date":"2026-12-07 08:00"}
  ],
  "opportunities": [
    {"id":"oh_demo_freelance_1","category":"freelance","title":"Landing page com integração de formulário","organization":"Estúdio Horizonte (Demo)","relevance_score":93,"status":"new","discovered_at":"2026-12-08","technologies":["HTML","CSS"],"summary":"Projeto fictício no Brasil. Landing page de uma seção com formulário integrado. Orçamento divulgado de R$ 350. Esforço estimado de 1 a 2 dias.","recommended_action":"Enviar uma proposta pelo anúncio original.","url":"https://example.com/demo/freelance/landing-page"},
    {"id":"oh_demo_os_1","category":"open_source","title":"acme-ai/full-stack-agent-starter","organization":"Acme AI (Demo)","relevance_score":95,"personalized_score":98,"status":"new","discovered_at":"2026-12-08","technologies":["FastAPI","Next.js","TypeScript","Docker"],"url":"https://example.com/demo/full-stack-agent-starter"},
    {"id":"oh_demo_job_1","category":"job","title":"Junior Full Stack Engineer (TypeScript / Python / AI)","organization":"NovaTech Cloud (Demo)","relevance_score":94,"personalized_score":94,"status":"new","discovered_at":"2026-12-08","technologies":["TypeScript","Python","PostgreSQL","AWS"],"url":"https://example.com/demo/jobs/junior-fullstack"},
    {"id":"oh_demo_tech_1","category":"technology","title":"Next.js 16.5 Release: Faster Builds & Agent Tooling","organization":"Framework Blog (Demo)","relevance_score":92,"personalized_score":92,"status":"new","discovered_at":"2026-12-08","technologies":["Next.js","React","TypeScript"],"url":"https://example.com/demo/blog/nextjs-release"},
    {"id":"oh_demo_job_2","category":"job","title":"Software Engineering Intern — Backend & Automation","organization":"Orbit Systems (Demo)","relevance_score":89,"personalized_score":89,"status":"new","discovered_at":"2026-12-08","technologies":["Python","FastAPI","Docker"],"url":"https://example.com/demo/jobs/backend-intern"},
    {"id":"oh_demo_hack_1","category":"hackathon","title":"Global Agentic Systems Hackathon 2026","organization":"DevForge Community (Demo)","relevance_score":88,"personalized_score":88,"status":"new","discovered_at":"2026-12-08","technologies":["AI Agents","APIs"],"url":"https://example.com/demo/hackathons/agentic-2026"},
    {"id":"oh_demo_news_1","category":"news","title":"Open Standards Coalition Announces Multi-Agent Interoperability Spec","organization":"TechWire (Demo)","relevance_score":86,"personalized_score":86,"status":"new","discovered_at":"2026-12-08","technologies":["AI Agents","Standards"],"url":"https://example.com/demo/news/agent-interop"},
    {"id":"oh_demo_biz_1","category":"business","title":"Automated Invoice Reconciliation for Solo Freelancers","organization":"Developer Forum (Demo)","relevance_score":82,"personalized_score":82,"status":"new","discovered_at":"2026-12-08","technologies":["SaaS","Automation"],"url":"https://example.com/demo/forum/invoice-pain"},
    {"id":"oh_demo_course_1","category":"course","title":"Free Cloud & Agentic AI Architecture Track","organization":"Cloud Academy (Demo)","relevance_score":80,"personalized_score":80,"status":"new","discovered_at":"2026-12-08","technologies":["AWS","AI Agents"],"url":"https://example.com/demo/courses/cloud-ai"}
  ]
};
