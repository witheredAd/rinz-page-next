import { NodeCompiler } from '@myriaddreamin/typst-ts-node-compiler';
import { createStarryNight, all } from '@wooorm/starry-night';

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function hastToHtml(node: any): string {
  if (!node) return '';
  if (node.type === 'text') return escapeHtml(node.value || '');
  if (node.type === 'root') return (node.children || []).map(hastToHtml).join('');
  if (node.type === 'element') {
    const cls = node.properties?.className;
    const classAttr = Array.isArray(cls) && cls.length ? ` class="${cls.join(' ')}"` : '';
    const inner = (node.children || []).map(hastToHtml).join('');
    return `<${node.tagName}${classAttr}>${inner}</${node.tagName}>`;
  }
  return '';
}

export interface TypstPostMeta {
  title?: string;
  desc?: string;
  date?: string;
  SpecTag?: string;
  Published?: string | boolean;
}

export interface CompiledTypstPost {
  meta: TypstPostMeta;
  html: string;
}

let compilerInstance: NodeCompiler | null = null;
let starryNightPromise: ReturnType<typeof createStarryNight> | null = null;
const compiledCache = new Map<string, CompiledTypstPost>();

function getCompiler() {
  if (!compilerInstance) {
    compilerInstance = NodeCompiler.create({
      workspace: process.cwd(),
    });
  }
  return compilerInstance;
}

function getStarryNight() {
  if (!starryNightPromise) {
    starryNightPromise = createStarryNight(all);
  }
  return starryNightPromise;
}

function decodeHtmlEntities(str: string): string {
  return str
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, '&');
}

async function highlightCodeBlocks(html: string): Promise<string> {
  const regex = /<pre><code(?: class="language-([^"]+)")?>([\s\S]*?)<\/code><\/pre>/g;
  const matches = [...html.matchAll(regex)];
  if (matches.length === 0) return html;

  const starryNight = await getStarryNight();
  let result = '';
  let lastIdx = 0;

  for (const m of matches) {
    result += html.slice(lastIdx, m.index!);
    const lang = m[1];
    const rawCode = decodeHtmlEntities(m[2]);
    const scope = lang ? starryNight.flagToScope(lang) : undefined;
    if (scope) {
      const tree = starryNight.highlight(rawCode, scope);
      result += `<pre><code class="language-${lang}">${hastToHtml(tree)}</code></pre>`;
    } else {
      result += m[0];
    }
    lastIdx = m.index! + m[0].length;
  }

  result += html.slice(lastIdx);
  return result;
}

export async function compileTypstFile(absPath: string): Promise<CompiledTypstPost> {
  const cached = compiledCache.get(absPath);
  if (cached) return cached;

  const compiler = getCompiler();
  const docRes = compiler.compileHtml({ mainFilePath: absPath });
  if (!docRes.result) {
    docRes.printDiagnostics();
    throw new Error(`Failed to compile Typst file: ${absPath}`);
  }

  const doc = docRes.result;

  // Query <post-meta> metadata block
  let meta: TypstPostMeta = {};
  try {
    const queried = compiler.query(doc, { selector: '<post-meta>' });
    if (Array.isArray(queried) && queried.length > 0 && queried[0]?.value) {
      const val = queried[0].value as Record<string, any>;
      meta = {
        title: val.title ?? undefined,
        desc: val.desc ?? undefined,
        date: val.date ?? undefined,
        SpecTag: val.tag ?? undefined,
        Published: val.published ?? true,
      };
    }
  } catch {
    // No <post-meta> tag in file — use defaults
  }

  const htmlRes = compiler.tryHtml(doc);
  if (!htmlRes.result) {
    throw new Error(`Failed to render Typst HTML for ${absPath}: ${htmlRes.takeDiagnostics()}`);
  }

  let bodyHtml = htmlRes.result.body();
  // Strip outer <body>...</body> wrapper if present
  bodyHtml = bodyHtml.replace(/^<body[^>]*>/i, '').replace(/<\/body>\s*$/i, '');
  bodyHtml = await highlightCodeBlocks(bodyHtml);

  compiler.evictCache(10);

  const compiled: CompiledTypstPost = { meta, html: bodyHtml };
  compiledCache.set(absPath, compiled);
  return compiled;
}
