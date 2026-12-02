<script lang="ts">
 import { onDestroy, onMount } from 'svelte';
 import SpiderWeb from '$lib/SpiderWeb.svelte';
 import SpiderSphere from '$lib/SpiderSphere.svelte';
 let glitchActive = false;
 let heroMode: 'sphere' | 'web' = 'web';
 let command = '';
 let history: string[] = ['SPIDERPANDA OS [version 0.5.0]', 'Type `help` to see available commands.'];
 let gameRunning = false;
 let target = 0;
 let guess = '';
 let gameMessage = 'Run `play` to start a tiny number-guessing game.';
 let glitchTimer: ReturnType<typeof setInterval> | undefined;
 let glitchEnd: ReturnType<typeof setTimeout> | undefined;
 let reducedMotion = false;
 let typedKicker = '';
 let typedRole = '';
 let typedKid = '';
 let typingDone = false;
 let typingTimers: ReturnType<typeof setTimeout>[] = [];
 const typeLine = (full: string, setter: (value: string) => void, delay: number, speed = 25) => { let i = 0; const tick = () => { i++; setter(full.slice(0, i)); if (i < full.length) typingTimers.push(setTimeout(tick, speed)); }; typingTimers.push(setTimeout(tick, delay)); };
 onMount(() => { if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) { typedKicker = 'THE HUMAN BEHIND THE PANDA'; typedRole = 'SAP BASIS Administrator by day. Freelancer, AI explorer, and tech-world wanderer after the 9-to-5.'; typedKid = 'I am 27, but honestly? I still consider myself a kid — just one with more tabs open. 🐼'; typingDone = true; return; } typeLine('THE HUMAN BEHIND THE PANDA', v => typedKicker = v, 350, 42); typeLine('SAP BASIS Administrator by day. Freelancer, AI explorer, and tech-world wanderer after the 9-to-5.', v => typedRole = v, 1550, 22); typeLine('I am 27, but honestly? I still consider myself a kid — just one with more tabs open. 🐼', v => { typedKid = v; if (v === 'I am 27, but honestly? I still consider myself a kid — just one with more tabs open. 🐼') typingDone = true; }, 3900, 22); });
 if (typeof window !== 'undefined') {
   reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
   if (!reducedMotion) glitchTimer = setInterval(() => { glitchActive = true; glitchEnd = setTimeout(() => glitchActive = false, 620); }, 10000);
 }
 function runCommand(raw = command) {
   const input = raw.trim(); if (!input) return;
   history = [...history, `sam@spiderpanda:~$ ${input}`];
   const [cmd, ...args] = input.toLowerCase().split(/\s+/);
   let output = '';
   if (cmd === 'help') output = 'help · about · stack · interests · contact · date · clear · play';
   else if (cmd === 'about') output = 'SAP BASIS Administrator by day; freelancer and AI/tech explorer after hours. 27, still a kid at heart.';
   else if (cmd === 'stack') output = 'SAP BASIS & OPERATIONS\nSAP NetWeaver · SAP HANA · BW/4HANA · SAP Analytics Cloud (SAC)\nSTMS / transports · client administration · system refresh/copy · kernel & DB upgrades · migrations · performance troubleshooting\nSAP CLOUD & INTEGRATION\nSAP BTP · SAP Cloud Connector · SAP Cloud ALM · SAP Solution Manager · SAP Business Data Cloud (BDC) · ServiceNow ITSM integration\nCLOUD & SCHEDULING\nAWS · Microsoft Azure · Google Cloud Platform (GCP) · Redwood workload automation\nAUTOMATION & MONITORING\nAI-assisted operations · alert monitoring · event management · incident routing · scripting and workflow automation\nPERSONAL TECH LAB\nLinux · systemd · networking · self-hosting · TypeScript · JavaScript · SvelteKit · Next.js · Rust · Python · SQLite · PostgreSQL · Supabase · n8n · llama.cpp · Qwen · RAG';
   else if (cmd === 'interests') output = 'Local-first AI · developer tools · automation · self-hosting · Linux · browser experiences · reverse engineering · playful interfaces.';
   else if (cmd === 'contact') output = 'GitHub: github.com/Soumyaranjan12 | Email: pandasoumyaranjan24@gmail.com';
   else if (cmd === 'date') output = new Date().toLocaleString();
   else if (cmd === 'clear') { history = []; command = ''; return; }
   else if (cmd === 'play') { target = Math.floor(Math.random() * 9) + 1; gameRunning = true; gameMessage = 'Guess a number from 1 to 9, then submit below.'; output = 'MINI GAME STARTED: guess the hidden number (1–9).'; }
   else if (cmd === 'sudo') output = 'Nice try. This panda follows least-privilege principles. 🐼';
   else if (cmd === 'whoami') output = 'sam — human builder, panda enthusiast, terminal enjoyer.';
   else output = `Command not found: ${cmd}. Type help to see the available commands.`;
   history = [...history, output]; command = '';
 }
 function submitGuess() {
   const n = Number(guess);
   if (!gameRunning) { gameMessage = 'Start the game first with `play` in the terminal.'; return; }
   if (!Number.isInteger(n) || n < 1 || n > 9) { gameMessage = 'Enter a whole number from 1 to 9.'; return; }
   if (n === target) { gameMessage = `You got it! ${target} was the number. Run play to try again.`; gameRunning = false; history = [...history, `GAME: correct — ${target}. GG!`]; }
   else gameMessage = n < target ? 'Too low. Try again.' : 'Too high. Try again.';
   guess = '';
 }

 onMount(() => {
   // A fresh visit should always begin at the hero, even if the shared URL contains
   // a stale #products fragment or the browser tries to restore a previous position.
   if ('scrollRestoration' in window.history) window.history.scrollRestoration = 'manual';
   const originalScrollBehavior = document.documentElement.style.scrollBehavior;
   document.documentElement.style.scrollBehavior = 'auto';
   const forceTop = () => {
     if (window.location.hash) {
       window.history.replaceState(window.history.state, '', window.location.pathname + window.location.search);
     }
     window.scrollTo(0, 0);
   };
   const topTimers = [0, 80, 250, 600].map(delay => window.setTimeout(forceTop, delay));
   window.addEventListener('pageshow', forceTop);

   const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
   const targets = document.querySelectorAll<HTMLElement>(
     '#products .section-heading, #products .product-card, #products .products-footnote, ' +
     '#about .section-heading, #about .about-lead, #about .about-body > p, #about .interest-tags, ' +
     '#career .section-heading, #career .career-item, #career .career-note, ' +
     '#interests .section-heading, #interests .interest-panels article, ' +
     '.stack-section .section-heading, .stack-grid > div, ' +
     '#terminal .section-heading, #terminal .terminal-window, #terminal .game-panel, #contact > *'
   );
   targets.forEach((target, index) => {
     target.classList.add('scroll-reveal-item');
     target.style.setProperty('--reveal-delay', `${Math.min(index % 4, 3) * 65}ms`);
   });
   if (reduceMotion || !('IntersectionObserver' in window)) {
     targets.forEach(target => target.classList.add('is-revealed'));
     return () => {
       topTimers.forEach(window.clearTimeout);
       window.removeEventListener('pageshow', forceTop);
       document.documentElement.style.scrollBehavior = originalScrollBehavior;
     };
   }

   document.documentElement.classList.add('scroll-reveal-ready');
   const observer = new IntersectionObserver(entries => {
     entries.forEach(entry => {
       entry.target.classList.toggle('is-revealed', entry.isIntersecting);
     });
   }, { threshold: 0.12, rootMargin: '-7% 0px -7% 0px' });
   targets.forEach(target => observer.observe(target));
   return () => {
     observer.disconnect();
     document.documentElement.classList.remove('scroll-reveal-ready');
     topTimers.forEach(window.clearTimeout);
     window.removeEventListener('pageshow', forceTop);
     document.documentElement.style.scrollBehavior = originalScrollBehavior;
   };
 });

 onMount(() => {
   const motionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
   const desktopQuery = window.matchMedia('(min-width: 861px) and (pointer: fine)');
   const syncHeroMode = () => { heroMode = !motionQuery.matches && desktopQuery.matches ? 'sphere' : 'web'; };
   syncHeroMode();
   motionQuery.addEventListener('change', syncHeroMode);
   desktopQuery.addEventListener('change', syncHeroMode);
   return () => {
     motionQuery.removeEventListener('change', syncHeroMode);
     desktopQuery.removeEventListener('change', syncHeroMode);
   };
 });

 function useWebHero() { heroMode = 'web'; }

 onDestroy(() => { if (glitchTimer) clearInterval(glitchTimer); if (glitchEnd) clearTimeout(glitchEnd); typingTimers.forEach(clearTimeout); });
</script>
<svelte:head>
 <title>SpiderPanda — Developer Playground</title>
 <meta name="description" content="SAP BASIS Administrator by day, freelancer and AI explorer after hours. Welcome to SpiderPanda, a curious corner of the internet." />
 <meta name="theme-color" content="#080d17" />
</svelte:head>
<main class:glitch-active={glitchActive} class="page-shell">
 <div class="grain" aria-hidden="true"></div><div class="ambient ambient-one" aria-hidden="true"></div><div class="ambient ambient-two" aria-hidden="true"></div>
 <header class="topbar" id="top"><a class="brand" href="#top"><span class="brand-mark">SP<span>✳</span></span> SPIDERPANDA<span class="brand-slash">.ONLINE</span></a><nav><a href="#products">PRODUCTS</a><a href="#about">ABOUT</a><a href="#career">CAREER</a><a href="#interests">INTERESTS</a><a href="#terminal">TERMINAL</a><a href="#contact">CONTACT</a></nav><span class="status"><i></i> BUILDING IN PUBLIC</span></header>
 <section class="hero section-wrap comic-hero">
  <div class="hero-art web-art" aria-label={heroMode === 'sphere' ? 'Interactive crimson wireframe sphere, animated with pointer movement' : 'Interactive crimson spiderweb, animated with pointer movement'}>
   {#if heroMode === 'sphere'}
    <SpiderSphere onunavailable={useWebHero} />
   {:else}
    <SpiderWeb />
   {/if}
   <span class="art-label label-a">FIELD / 001</span><span class="art-label label-b">WEB.NODE</span>
   <span class="art-cross" aria-hidden="true">✳</span><span class="art-square" aria-hidden="true"></span>
   <div class="art-caption">CONNECTED BY<br/>CURIOSITY.</div>
  </div>
  <div class="hero-bio typewriter-bio" aria-live="polite">
   <div class="typing-prompt"><span>spiderpanda@earth:~$</span> whoami</div>
   <div class="typing-line kicker-line"><span class="prompt-mark">&gt;</span><span class="typed-kicker">{typedKicker}</span>{#if !typedKicker}<span class="typing-cursor"></span>{/if}</div>
   <div class="typing-line"><span class="prompt-mark">&gt;</span><span class="typed-role">{typedRole}</span>{#if typedKicker && !typedRole}<span class="typing-cursor"></span>{/if}</div>
   <div class="typing-line kid-line"><span class="prompt-mark">&gt;</span><span class="typed-kid">{typedKid}</span>{#if typedRole && !typingDone}<span class="typing-cursor"></span>{/if}</div>
   <div class="hero-actions"><a class="button-primary" href="#about">A little about me <span>↘</span></a><a class="button-quiet" href="https://github.com/Soumyaranjan12" target="_blank" rel="noreferrer">GitHub ↗</a></div>
  </div>
 </section>
 <section class="ticker" aria-label="Areas of interest"><div>LOCAL-FIRST AI <b>✳</b> DEVTOOLS <b>✳</b> AUTOMATION <b>✳</b> SELF-HOSTING <b>✳</b> LINUX <b>✳</b> EXPERIMENTAL WEB <b>✳</b> LOCAL-FIRST AI <b>✳</b> DEVTOOLS <b>✳</b> AUTOMATION <b>✳</b> SELF-HOSTING <b>✳</b></div></section>
 <section class="section-wrap products-section" id="products">
  <div class="section-heading">
   <span class="section-index">01 / THE SPIDERPANDA UNIVERSE</span>
   <h2>Ideas that escape the <span class="accent">browser tab.</span></h2>
   <p class="section-sub">Two things I am building: practical UI building blocks and a privacy-first PDF workspace. Pick one and explore.</p>
  </div>
  <div class="product-grid">
   <article class="product-card product-card-ui">
    <div class="product-card-top"><span class="product-index">PRODUCT / 001</span><span class="product-live"><i></i> LIVE PLAYGROUND</span></div>
    <div class="product-preview preview-ui" aria-hidden="true">
     <div class="preview-toolbar"><span></span><span></span><span></span><small>SPIDERPANDA / CREATIVE LAB</small></div>
     <div class="preview-ui-body"><div class="preview-sidebar"><i></i><i></i><i></i><i></i></div><div class="preview-board"><div class="preview-board-title"></div><div class="preview-row"><span class="preview-button"></span><span class="preview-pill"></span><span class="preview-switch"></span></div><div class="preview-metrics"><i></i><i></i><i></i></div><div class="preview-chart"><span></span><span></span><span></span><span></span><span></span><span></span><span></span><span></span></div></div></div>
    </div>
    <div class="product-copy"><span class="product-kicker">FOR DEVELOPERS & DESIGNERS</span><h3>SpiderPanda <span>Creative Lab</span></h3><p>A growing library of interactive UI components with live previews, editable demos, practical controls, and copy-ready examples. Experiment first; take the code with you.</p><div class="product-tags"><span>COMPONENTS</span><span>LIVE PREVIEWS</span><span>EDITABLE ANALYTICS</span></div><div class="product-actions"><a class="button-primary" href="https://components.spiderpanda.online/" target="_blank" rel="noreferrer">Explore components <span>↗</span></a></div></div>
   </article>
   <article class="product-card product-card-pdf">
    <div class="product-card-top"><span class="product-index">PRODUCT / 002</span><span class="product-live"><i></i> BROWSER-BASED</span></div>
    <div class="product-preview preview-pdf" aria-hidden="true">
     <div class="preview-toolbar"><span></span><span></span><span></span><small>PAPERPANDA / WORKSPACE</small></div>
     <div class="preview-pdf-body"><div class="preview-pdf-sidebar"><i></i><i></i><i></i><i></i><i></i></div><div class="preview-pdf-main"><div class="preview-pdf-title"></div><div class="preview-file"><b>PDF</b><span><i></i><i></i></span><em>READY</em></div><div class="preview-file"><b>IMG</b><span><i></i><i></i></span><em>READY</em></div><div class="preview-process"><span></span><b>PROCESS LOCALLY</b><span></span></div></div></div>
    </div>
    <div class="product-copy"><span class="product-kicker">FOR EVERYDAY DOCUMENT WORK</span><h3>PaperPanda <span>PDF Studio</span></h3><p>Merge, split, organize, rotate, and transform PDFs or images in your browser. Files are processed client-side, with no account and no document-upload backend.</p><div class="product-tags"><span>PRIVACY-FIRST</span><span>NO ACCOUNT</span><span>LOCAL PROCESSING</span></div><div class="product-actions"><a class="button-primary" href="https://pdf.spiderpanda.online/" target="_blank" rel="noreferrer">Open PDF tools <span>↗</span></a></div></div>
   </article>
  </div>
  <p class="products-footnote"><span>✳</span> Small, independent products — built to learn in public and become more useful with every iteration.</p>
 </section>
 <section class="section-wrap about-section" id="about"><div class="section-heading"><span class="section-index">02 / ABOUT</span><h2>Built by curiosity.<br/><span class="muted">Powered by rabbit holes.</span></h2></div><div class="about-grid"><p class="about-lead">My day job is SAP BASIS Administration. Outside those 9-to-5 hours, I freelance and explore the wider tech world because curiosity rarely clocks out on time.</p><div class="about-body"><p>I am especially curious about local AI, automation, developer tools, Linux, self-hosting, and how the pieces fit together under the hood. Freelancing gives me room to explore beyond my day-to-day role and keep learning by doing.</p><p>And yes, I am 27 — but I still consider myself a kid at heart. The only real difference is that my curiosity now comes with a terminal window, too many browser tabs, and the occasional systemd service to debug.</p><div class="interest-tags"><span>LOCAL AI</span><span>BROWSER AUTOMATION</span><span>HOMELAB</span><span>OPEN SOURCE</span><span>REVERSE ENGINEERING</span><span>INTERACTIVE UI</span></div></div></div></section>
 <section class="section-wrap career-section" id="career"><div class="section-heading"><span class="section-index">03 / THE DAY JOB</span><h2>Enterprise by day.<br/><span class="muted">Curiosity after hours.</span></h2><p class="section-sub">A career in keeping SAP landscapes healthy, connected, and available — with plenty left to explore after work.</p></div><div class="career-timeline">
 <article class="career-item current"><div class="career-date">JAN 2026 — PRESENT <span>· BENGALURU</span></div><div class="career-main"><div class="career-roleline"><h3>IBS Engineering Specialist</h3><span class="career-company">AMADEUS</span></div><p>Working across SAP Basis operations, cloud integrations, and operational automation.</p><ul><li>Configured SAP Cloud ALM and bidirectional ServiceNow ITSM integration for event management and incident routing.</li><li>Integrated AI-driven tools into SAP workflows to automate routine operational tasks.</li><li>Worked on SAC migration and BW/4HANA connectivity with SAP Business Data Cloud.</li><li>Manage Cloud Connector configuration, performance tuning, system refreshes, and landscape security.</li></ul><div class="career-tags"><span>SAP CLOUD ALM</span><span>SERVICENOW</span><span>BTP / BDC</span><span>AUTOMATION</span></div></div></article>
 <article class="career-item"><div class="career-date">FEB 2024 — JAN 2026 <span>· BENGALURU</span></div><div class="career-main"><div class="career-roleline"><h3>Consultant</h3><span class="career-company">DELOITTE</span></div><p>Supported SAP systems hosted on AWS for a major Canadian postal service.</p><ul><li>Maintained SAP landscapes spanning AWS infrastructure, HANA databases, and middleware.</li><li>Executed upgrades, patch deployments, and system refreshes.</li><li>Administered SAP Cloud Connector and BTP integrations.</li><li>Set up Solution Manager and alert monitoring to support availability and business continuity.</li></ul><div class="career-tags"><span>AWS</span><span>SAP HANA</span><span>BTP</span><span>SOLUTION MANAGER</span></div></div></article>
 <article class="career-item"><div class="career-date">OCT 2022 — FEB 2024 <span>· BENGALURU</span></div><div class="career-main"><div class="career-roleline"><h3>Associate</h3><span class="career-company">COGNIZANT</span></div><p>Supported a large healthcare SAP landscape with a focus on availability and operational reliability.</p><ul><li>Handled troubleshooting, STMS and transport administration, client administration, and performance analysis.</li><li>Contributed to SAP and database installations/upgrades, kernel upgrades, system refreshes, system copies, and migrations.</li></ul><div class="career-tags"><span>SAP BASIS</span><span>STMS</span><span>MIGRATIONS</span></div></div></article>
 <article class="career-item"><div class="career-date">APR 2022 — OCT 2022 <span>· PUNE</span></div><div class="career-main"><div class="career-roleline"><h3>Associate Consultant</h3><span class="career-company">NTT DATA BUSINESS SOLUTIONS</span></div><p>Worked with SAP Solution Manager on proactive monitoring and alert management.</p><ul><li>Investigated system alerts, recommended fixes, and supported improvements to keep customer systems running smoothly.</li><li>Managed IT calendars and work modes according to client requirements and planned activities.</li></ul><div class="career-tags"><span>SOLUTION MANAGER</span><span>MONITORING</span></div></div></article>
 <article class="career-item"><div class="career-date">JUN 2019 — APR 2022 <span>· PUNE</span></div><div class="career-main"><div class="career-roleline"><h3>Associate Consultant</h3><span class="career-company">WIPRO</span></div><p>Helped maintain a large SAP landscape for a global fragrance customer.</p><ul><li>Supported 24/7 availability through troubleshooting, transport and client administration, and performance analysis.</li><li>Worked on SAP installations and upgrades, database upgrades, kernel upgrades, system refreshes, system copies, and migrations.</li></ul><div class="career-tags"><span>SAP NETWEAVER</span><span>SAP HANA</span><span>UPGRADES</span></div></div></article>
 </div><p class="career-note">The enterprise side keeps systems running. The after-hours side keeps me curious.</p></section>
 <section class="section-wrap interests-section" id="interests"><div class="section-heading"><span class="section-index">04 / CURIOSITY MAP</span><h2>My brain has too many <span class="accent">tabs open.</span></h2><p class="section-sub">Outside the day job, I follow the rabbit holes that make technology feel new again.</p></div><div class="interest-panels"><article><span class="interest-symbol">◉</span><h3>AI, locally</h3><p>Local language models, private AI setups, RAG, and figuring out what small hardware can do.</p></article><article><span class="interest-symbol">⌘</span><h3>Automation & tools</h3><p>Making repetitive work easier with scripts, agents, browser workflows, and useful little utilities.</p></article><article><span class="interest-symbol">⌁</span><h3>Linux & homelab</h3><p>Self-hosted services, networking, systemd, remote access, and learning by fixing what I break.</p></article><article><span class="interest-symbol">✳</span><h3>Curious by default</h3><p>Reverse engineering, playful interfaces, open-source tools, and any idea that starts with “what if?”</p></article></div></section>
 <section class="section-wrap stack-section"><div class="section-heading"><span class="section-index">05 / TOOLBOX</span><h2>Tools of the <span class="accent">trade.</span></h2></div><div class="stack-grid"><div><span class="stack-number">A</span><h3>BUILD</h3><p>TypeScript · JavaScript · SvelteKit · Next.js · HTML/CSS</p></div><div><span class="stack-number">B</span><h3>ORCHESTRATE</h3><p>Rust · Python · n8n · APIs · browser automation</p></div><div><span class="stack-number">C</span><h3>RUN</h3><p>Linux · systemd · SQLite · PostgreSQL · self-hosted services</p></div><div><span class="stack-number">D</span><h3>EXPLORE</h3><p>Qwen · llama.cpp · RAG · local inference · reverse engineering</p></div></div></section>
 <section class="section-wrap terminal-section" id="terminal"><div class="section-heading"><span class="section-index">06 / INTERACTIVE SHELL</span><h2>Careful, it has <span class="accent">opinions.</span></h2><p class="section-sub">A tiny pretend terminal. Try <code>help</code>, <code>about</code>, <code>stack</code>, <code>interests</code>, <code>sudo</code>, or <code>play</code>.</p></div><div class="terminal-window"><div class="terminal-titlebar"><div class="window-dots"><i></i><i></i><i></i></div><span>spiderpanda@playground: ~</span><span class="terminal-lock">LOCAL SIMULATION</span></div><div class="terminal-output" aria-live="polite">{#each history as line}<div class:prompt-line={line.startsWith('sam@')} class="terminal-row">{line}</div>{/each}</div><form class="terminal-input-row" onsubmit={(e) => { e.preventDefault(); runCommand(); }}><label for="command">sam@spiderpanda:~$</label><input id="command" bind:value={command} autocomplete="off" spellcheck="false" placeholder="type a command..." aria-label="Terminal command"/><button type="submit" aria-label="Run command">↵</button></form><div class="quick-commands">{#each ['help','about','stack','interests','play'] as quick}<button onclick={() => runCommand(quick)}>{quick}</button>{/each}</div></div>{#if gameRunning || gameMessage !== 'Run `play` to start a tiny number-guessing game.'}<div class="game-panel"><div><span class="section-index">BONUS PROCESS / 009</span><h3>Number Goblin</h3><p>{gameMessage}</p></div><form onsubmit={(e) => { e.preventDefault(); submitGuess(); }}><input bind:value={guess} type="number" min="1" max="9" placeholder="1–9" aria-label="Guess a number"/><button class="button-primary" type="submit">Guess ↗</button></form></div>{/if}</section>
 <section class="contact-section section-wrap" id="contact"><span class="section-index">07 / SAY HELLO</span><h2>Have a weird idea?<br/><span class="accent">Let's make it real.</span></h2><p>Open to interesting conversations, collaborative experiments, and ideas that start with “this might be silly, but…”</p><div class="contact-actions"><a class="button-primary" href="mailto:pandasoumyaranjan24@gmail.com">Email me ↗</a><a class="button-quiet" href="https://github.com/Soumyaranjan12" target="_blank" rel="noreferrer">GitHub profile ↗</a></div></section>
 <footer class="site-footer"><a class="brand" href="#top"><span class="brand-mark">SP<span>✳</span></span> SPIDERPANDA</a><span>MADE WITH CURIOSITY <b>✳</b> AND TOO MANY TERMINALS</span><a href="#top">BACK TO TOP ↑</a></footer>
</main>
