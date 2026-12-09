# Product Strategy Document

**Product Name:** [Product Name]  
**Date:** [YYYY-MM-DD]  
**Author:** [Your Name]  
**Version:** [1.0]  
**Status:** [Draft / Under Review / Approved]

---

## Executive Summary

<!-- 2-3 sentence overview of the strategy -->

[Brief statement of vision, target market, and strategic approach]

---

## 1. Vision & Mission

### Vision Statement

<!-- Where is this product going? What future are we building toward? -->

[1-2 paragraphs describing the aspirational future state. Example: "We envision a world where every solo developer can launch production-grade SaaS products in weeks, not months, by eliminating operational complexity and focusing purely on product differentiation."]

### Mission Statement

<!-- What do we do today to realize that vision? -->

[1-2 sentences describing current purpose. Example: "We provide infrastructure automation and opinionated best practices that collapse the 0-to-production timeline for technical founders."]

### Core Values

<!-- Principles that guide product decisions -->

1. **[Value Name]**: [Description of what this means in practice]
2. **[Value Name]**: [Description]
3. **[Value Name]**: [Description]
4. **[Value Name]**: [Description]

**Example:**
- **Speed Over Perfection**: Ship MVPs fast, iterate based on real usage
- **Opinionated Defaults**: Reduce choice paralysis with sensible conventions
- **Solo-First UX**: No meetings, no coordination overhead, no team assumptions

---

## 2. Strategic Pillars

<!-- 3-5 big bets that drive the product forward -->

### Pillar 1: [Name]

**What**: [What are we building/improving?]  
**Why**: [What problem does this solve?]  
**How**: [Key initiatives or tactics]  
**Success Metric**: [How do we measure this?]

### Pillar 2: [Name]

**What**: [What are we building/improving?]  
**Why**: [What problem does this solve?]  
**How**: [Key initiatives or tactics]  
**Success Metric**: [How do we measure this?]

### Pillar 3: [Name]

**What**: [What are we building/improving?]  
**Why**: [What problem does this solve?]  
**How**: [Key initiatives or tactics]  
**Success Metric**: [How do we measure this?]

### Pillar 4: [Name] (Optional)

**What**: [What are we building/improving?]  
**Why**: [What problem does this solve?]  
**How**: [Key initiatives or tactics]  
**Success Metric**: [How do we measure this?]

### Pillar 5: [Name] (Optional)

**What**: [What are we building/improving?]  
**Why**: [What problem does this solve?]  
**How**: [Key initiatives or tactics]  
**Success Metric**: [How do we measure this?]

---

## 3. Market Positioning

### Target Market

**Primary Segment:**
- **Who**: [Demographics, role, company size]
- **Pain**: [What keeps them up at night?]
- **Current Solution**: [What do they use today?]
- **Budget**: [Willingness to pay]

**Example:**
- **Who**: Solo technical founders, 1-3 years experience, building B2B SaaS
- **Pain**: Spending 70% of time on DevOps/infrastructure instead of product features
- **Current Solution**: Manual Docker + AWS setup, copy-pasting from blog posts
- **Budget**: $50-200/month for tools that save time

**Secondary Segment (if applicable):**
- **Who**: [...]
- **Pain**: [...]
- **Current Solution**: [...]
- **Budget**: [...]

### Beachhead Decision

Compare up to three plausible initial segments. Score only from evidence; label unsupported judgments as assumptions and link the supporting interview or market research.

| Segment | Pain / urgency | WTP evidence | Buyer reachability | Solo serviceability | Decision / evidence link |
|---|---|---|---|---|---|
| [Segment A] | [Evidence / assumption] | [Signal] | [How reachable] | [Constraints] | [Select / defer + source] |

Select one initial segment. For that segment, compare up to three channels by access to qualified users, time/cost to run a first test, repeatability, and result attribution; select one channel and record its first test and success signal under Go-To-Market Strategy. Keep this decision proportional: do not complete unused rows just to fill the table.

### Value Proposition

**One-Line Hook:**  
[Single sentence that captures the core benefit. Example: "Launch production-ready SaaS apps in 7 days without touching Kubernetes."]

**Detailed Value Prop:**

**For** [target customer]  
**Who** [statement of need]  
**The** [product name]  
**Is a** [product category]  
**That** [key benefit]  
**Unlike** [primary competitive alternative]  
**Our product** [statement of primary differentiation]

**Example:**  
For solo technical founders who want to ship SaaS products fast, LaunchKit is an opinionated starter framework that provides production-grade infrastructure in one command. Unlike Heroku (expensive, locked-in) or manual AWS setup (weeks of work), LaunchKit gives you full control with zero DevOps overhead.

### Differentiation

**What makes us unique?**

1. **[Differentiator 1]**: [Why competitors can't copy this easily]
2. **[Differentiator 2]**: [Why this matters to customers]
3. **[Differentiator 3]**: [How this creates defensibility]

**Example:**
1. **No "Team" Assumptions**: Every feature works for n=1. No Slack integrations, no approval workflows, no user management overhead.
2. **Opinionated Stack**: We pick the best tool for each layer. No choice paralysis. Easy swaps if you outgrow defaults.
3. **Infrastructure as Code Included**: Full Terraform + CI/CD from day one. Scale to $1M ARR on the same foundation.

---

## 4. Competitive Strategy

### Competitive Landscape

| Competitor | Strength | Weakness | Our Advantage |
|------------|----------|----------|---------------|
| [Competitor A] | [What they do well] | [Where they fall short] | [Why we win] |
| [Competitor B] | [What they do well] | [Where they fall short] | [Why we win] |
| [Competitor C] | [What they do well] | [Where they fall short] | [Why we win] |

**Example:**

| Competitor | Strength | Weakness | Our Advantage |
|------------|----------|----------|---------------|
| Heroku | Dead simple deployment | $$$, no control, vendor lock-in | We cost 1/10th and give full ownership |
| AWS + DIY | Total control | Weeks of setup, steep learning curve | We provide the same control in 1 command |
| Vercel | Amazing DX for Next.js | Only frontend, no backend infra | We do full-stack: DB, queues, auth, API |

### Moats & Defensibility (Hamilton Helmer 7 Powers Taxonomy)

**What prevents competitors from copying us? (Classify under 7 Powers: Switching Costs, Network Effects, Counter-Positioning, Scale Economies, Process Power, Branding, Cornered Resource)**

1. **[Power / Moat Type]**: [Description]
   - **Example**: **Switching Costs** - User accounting ledger and tax history creates high inertia; export/migration to alternatives causes operational friction.
   - **Example**: **Counter-Positioning** - Incumbent legacy software relies on high seat licenses; our flat micro-tier cannot be copied without cannibalizing their core revenue.

2. **[Power / Moat Type]**: [Description]
   - **Example**: **Integration Ecosystem** - 50+ pre-configured integrations (Stripe, Auth0, Sentry). Takes years to replicate.

3. **[Power / Moat Type]**: [Description]
   - **Example**: **Opinionated Defaults / Process Power** - We've battle-tested these choices across 500+ production apps. Competitors guess.

### Riskiest Assumption Test (RAT) Framework

Summarize the highest-priority open assumptions from the shared M00–M05 assumption ledger. Keep IDs, evidence, status, and next steps in that ledger; this table links the strategy to the selected test and does not create a parallel register.

| Assumption ID (ledger link) | Category (Desirability / Feasibility / Viability / Usability) | Hypothesis summary | Decision impact | Linked test / success signal | Ledger status |
|---|---|---|---|---|---|
| [ASM-001] | [Risk category] | [Short hypothesis] | [What decision changes if false] | [Test + measurable signal] | [OPEN / TESTING / VALIDATED / DISPROVEN] |

### Strategic Response to Threats

**If [Competitor X] launches [feature]:**
- Our response: [React how?]
- Timeline: [When to act?]
- Priority: [High/Medium/Low]

**If market shifts to [trend]:**
- Our adaptation: [How do we pivot?]
- Investment: [What resources needed?]

---

## 5. Go-To-Market Strategy

### Acquisition Channels

**Primary Channel:**
- **Channel**: [SEO / Paid Ads / Community / Partnerships / etc.]
- **Tactic**: [Specific approach]
- **Target CAC**: [Cost per customer]
- **Expected Volume**: [Customers per month]

**Example:**
- **Channel**: SEO + Technical Content
- **Tactic**: 50 in-depth guides on "solo SaaS setup" keywords. Intercept devs Googling "how to deploy Next.js to AWS"
- **Target CAC**: $20 (organic)
- **Expected Volume**: 500 trials/month by Month 6

**Secondary Channel:**
- **Channel**: [...]
- **Tactic**: [...]
- **Target CAC**: [...]
- **Expected Volume**: [...]

**Tertiary Channel:**
- **Channel**: [...]
- **Tactic**: [...]
- **Target CAC**: [...]
- **Expected Volume**: [...]

### Launch Plan

**Phase 1: Private Beta (Month 1-2)**
- Audience: 50 handpicked early adopters
- Goal: Validate core workflow, collect feedback
- Success: 70% activation rate, 5 case studies

**Phase 2: Public Beta (Month 3-4)**
- Audience: Open waitlist (500 cap)
- Goal: Stress-test onboarding, iterate on docs
- Success: 50% trial-to-paid conversion

**Phase 3: General Availability (Month 5)**
- Audience: Public launch (Product Hunt, HN, Twitter)
- Goal: Hit $5K MRR
- Success: 100 paying customers

### Pricing Strategy

**Model**: [Freemium / Free Trial + Paid / Usage-Based / Flat Fee]

**Tiers:**

| Tier | Price | Target Persona | Key Limits |
|------|-------|----------------|------------|
| [Free/Starter] | $0 or $X/mo | [Who] | [What's restricted] |
| [Pro] | $Y/mo | [Who] | [What's included] |
| [Enterprise] | $Z/mo | [Who] | [Custom features] |

**Pricing Rationale:**
- [Why this anchoring? Price between the next-best alternative and perceived customer value — never cost-plus or blind competitor cloning.]
- [What's the value metric? Verify: *"As a customer uses more of this metric, do they visibly get more value?"* Let the value metric choose flat, seat, usage, transaction, or hybrid pricing.]
- [Day-1 pricing discipline: pick a round order-of-magnitude bet matching your buyer tier (~$10 prosumer / ~$100 SMB / ~$1,000 mid-market, adapted to local purchasing power) and **avoid the ultra-low "$9 trap"** that attracts high-churn false traction and traps future price increases.]

---

## 6. North Star Metric

### Definition

**Our North Star Metric:** [Metric Name]  
**Business Game**: [Attention (time spent) / Transaction (completed exchanges) / Productivity (tasks/outcomes completed efficiently)] *(NSM must reflect delivered customer value — never raw revenue or vanity signups)*

**Formula:** [How is it calculated?]

**Why This Metric:**
- Aligns with revenue: [Explain correlation]
- Reflects product value: [How does it measure success delivery?]
- Actionable: [Can we move it through product changes?]

**Example:**
- **Metric**: Number of apps deployed to production per week
- **Formula**: COUNT(DISTINCT deployments WHERE status='live' AND created_at > NOW() - 7 days)
- **Why**: Deployments = value delivered. More deployments = customers shipping faster = willing to pay.

### Target Trajectory

| Month | Target | Rationale |
|-------|--------|-----------|
| Month 1 | [Number] | [Why realistic] |
| Month 3 | [Number] | [Growth assumption] |
| Month 6 | [Number] | [Milestone marker] |
| Month 12 | [Number] | [End-of-year goal] |

### Leading Indicators

**If North Star drops, check these first:**

1. **[Leading Metric 1]**: [What to watch]
   - **Example**: Trial signup rate (NSM drop often preceded by signup slowdown)
2. **[Leading Metric 2]**: [What to watch]
   - **Example**: Time-to-first-deploy (slow onboarding kills NSM)
3. **[Leading Metric 3]**: [What to watch]
   - **Example**: CLI install success rate (broken setup = no deployments)

---

## 7. Strategic Risks & Mitigations

### 7.1 Adversarial Strategy Red-Team (Top 3–5 Load-Bearing Kill-Assumptions)

*Steelman each load-bearing claim first, then attack it as a falsifiable `"Fails if ___"` condition ranked by `(impact if wrong) × (likelihood wrong) × (cheapness to test)`. Explicitly record what holds up — never manufacture doubt.*

| Load-Bearing Claim | Fails If (Falsifiable Condition) | Cheapest Test This Week | Kill Criterion | Pre-Mortem Class |
| :--- | :--- | :--- | :--- | :---: |
| [Core market / GTM / moat claim] | [Concrete condition that breaks the plan] | [Smallest 1-week probe or data check] | [Exact threshold to stop or pivot] | [Tiger (Blocking / Fast-Follow / Track) / Paper Tiger / Elephant] |
| [Claim 2] | [Fails if...] | [Test] | [Threshold] | [Tiger / Paper Tiger / Elephant] |
| [Claim 3] | [Fails if...] | [Test] | [Threshold] | [Tiger / Paper Tiger / Elephant] |

- **What Holds Up (Evidenced Strengths)**: [State which strategic premises are already well-supported by primary data]
- **Unassessed Gaps**: [State what could not be stress-tested yet due to missing evidence]

### 7.2 Detailed Risk Mitigations

*Expand each Launch-Blocking Tiger from §7.1 into concrete prevention and contingency steps:*

#### Risk 1: [Risk Name]

**Probability**: [High / Medium / Low]  
**Impact**: [High / Medium / Low]  
**Description**: [What could go wrong?]  
**Mitigation**: [How do we reduce/prevent it?]  
**Contingency**: [If it happens anyway, then what?]

#### Risk 2: [Risk Name]

**Probability**: [High / Medium / Low]  
**Impact**: [High / Medium / Low]  
**Description**: [What could go wrong?]  
**Mitigation**: [How do we reduce/prevent it?]  
**Contingency**: [If it happens anyway, then what?]

#### Risk 3: [Risk Name]

**Probability**: [High / Medium / Low]  
**Impact**: [High / Medium / Low]  
**Description**: [What could go wrong?]  
**Mitigation**: [How do we reduce/prevent it?]  
**Contingency**: [If it happens anyway, then what?]

---

## 8. Strategic Roadmap (Next 12 Months)

### Q1: [Quarter Theme]

**Focus**: [What's the big push?]

**Key Initiatives:**
1. [Initiative]
2. [Initiative]
3. [Initiative]

**Exit Criteria**: [How do we know Q1 was successful?]

### Q2: [Quarter Theme]

**Focus**: [What's the big push?]

**Key Initiatives:**
1. [Initiative]
2. [Initiative]
3. [Initiative]

**Exit Criteria**: [How do we know Q2 was successful?]

### Q3: [Quarter Theme]

**Focus**: [What's the big push?]

**Key Initiatives:**
1. [Initiative]
2. [Initiative]
3. [Initiative]

**Exit Criteria**: [How do we know Q3 was successful?]

### Q4: [Quarter Theme]

**Focus**: [What's the big push?]

**Key Initiatives:**
1. [Initiative]
2. [Initiative]
3. [Initiative]

**Exit Criteria**: [How do we know Q4 was successful?]

---

## 9. Stakeholder Alignment

**Who needs to approve this strategy?**

| Stakeholder | Role | Sign-Off Date | Notes |
|-------------|------|---------------|-------|
| [Name] | [CEO/CTO/etc.] | [Date] | [Any conditions] |
| [Name] | [Investor/Advisor] | [Date] | [Feedback] |

**Review Cadence:**
- **Monthly**: Review North Star Metric progress
- **Quarterly**: Re-assess strategic pillars, adjust roadmap
- **Annually**: Full strategy refresh

---

## Appendix

### Supporting Documents

- [Link to Market Research Template]
- [Link to Competitive Landscape Analysis]
- [Link to Product Roadmap]
- [Link to OKR Document]

### Change Log

| Date | Version | Changes | Author |
|------|---------|---------|--------|
| [YYYY-MM-DD] | 1.0 | Initial draft | [Name] |
| [YYYY-MM-DD] | 1.1 | [What changed] | [Name] |

---

**Next Steps:**
1. [Action item with owner and deadline]
2. [Action item with owner and deadline]
3. [Action item with owner and deadline]

---

## 10. Explicit Kill Criteria & Abandonment Thresholds (Ambang Gugur)

*Clear, measurable conditions under which the product or venture must be terminated or fundamentally pivoted:*

1. **Market Validation Kill**: Survey intent-to-buy falls below **15%** across ≥ 30 qualified respondents AND waitlist landing conversion drops below **2.0%** after ≥ 100 targeted visitors. (Canonical bands: `docs/modules/00_PRODUCT_DISCOVERY_STRATEGY.md` §1b — a waitlist between 2.0% and 4.9% triggers `RETEST`, not a kill.)
2. **Economic Kill**: Estimated CAC exceeds LTV / 3, or gross margins drop below **70%** after third-party API and infrastructure hosting costs.
3. **Execution Kill**: Core architecture spike or POC cannot achieve MVP scope within 6 weeks for a solo developer.
4. **Regulatory Kill**: Business model legally mandates banking or direct lending licenses exceeding solo entity capacity.
