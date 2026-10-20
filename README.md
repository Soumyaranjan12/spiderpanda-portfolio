# SpiderPanda

SpiderPanda is a personal developer playground and home for small, independent products.

## Explore the products

- **SpiderPanda Creative Lab** — interactive UI components, live previews, editable analytics demos, and copy-ready examples: https://soumyaranjan12.github.io/spider-liquid/
- **PaperPanda PDF Studio** — client-side PDF tools designed to keep document processing in the browser: https://soumyaranjan12.github.io/paperpanda/
- **Personal playground** — career, interests, tech stack, and a simulated interactive terminal.

## Local development

Requirements: Node.js 20+ and npm.

```bash
npm install
npm run check
npm run dev -- --host 0.0.0.0 --port 5179
```

## Build and preview

```bash
npm run build
npm run preview -- --host 127.0.0.1 --port 4173
```

The static output is generated in `build/`. To build for the GitHub Pages project URL, set `BASE_PATH=/spiderpanda-portfolio`; local development and a future custom-domain root deployment can leave `BASE_PATH` unset.

## GitHub Pages deployment

The `.github/workflows/pages.yml` workflow builds the static site on pushes to `master` and deploys it with GitHub Actions.

1. Open **Settings → Pages** in this repository.
2. Set **Build and deployment → Source** to **GitHub Actions**.
3. Check the **Actions** tab for the build and deployment result.

The expected test URL is https://soumyaranjan12.github.io/spiderpanda-portfolio/.

**Repository visibility note:** this repository is private. GitHub Pages for private repositories requires an eligible paid GitHub plan. On GitHub Free, Pages requires a public repository. Published Pages content is publicly accessible, so review repository contents before enabling public deployment.

## Terminal

The `stack` command displays the SAP BASIS landscape and tools listed by the owner, cloud platforms and integration technologies, operations, automation, and personal tech lab. It is a simulated terminal; commands do not execute on the host.
