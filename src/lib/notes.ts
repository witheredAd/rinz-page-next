import { execFileSync } from 'node:child_process';
import { readdirSync, statSync } from 'node:fs';
import path from 'node:path';
import { readSync } from 'to-vfile';
import { matter } from 'vfile-matter';
import { compileTypstFile } from './typst';

export type NoteKind = 'md' | 'mdx' | 'typ';

export interface NoteMeta {
  title: string;
  desc: string;
  date: string;
  SpecTag?: string;
}

export interface NoteEntry {
  /** Relative path like "搞机/UniXNU 折腾记与 UniKeys 屏幕键盘.typ" */
  path: string;
  folder: string;
  fileName: string;
  kind: NoteKind;
  absPath: string;
  meta: NoteMeta;
}

const notesRoot = path.join(process.cwd(), 'src/notes');

function formatDateFromMs(ms: number): string {
  const d = new Date(ms);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}/${m}/${day}`;
}

function stripExcerpt(raw: string): string {
  return raw
    .replace(/^---[\s\S]*?---/, '')
    .replace(/!\[\[[^\]]+\]\]/g, '')
    .replace(/\[![a-zA-Z]+\]\s*/g, '')
    .replace(/<[^>]+>/g, '')
    .replace(/\r?\n/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 120);
}

function getFallbackDate(absPath: string, mtimeMs: number): string {
  try {
    const out = execFileSync('git', ['log', '-1', '--format=%ct', '--', absPath], {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
    }).trim();
    if (out) {
      const sec = Number(out);
      if (Number.isFinite(sec) && sec > 0) return formatDateFromMs(sec * 1000);
    }
  } catch {
    // fallback to mtime
  }
  return formatDateFromMs(mtimeMs);
}

let cachedNotes: NoteEntry[] | null = null;

export async function getAllNotes(): Promise<NoteEntry[]> {
  if (cachedNotes) return cachedNotes;

  const entries: NoteEntry[] = [];
  const subDirs = readdirSync(notesRoot, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name);

  for (const folder of subDirs) {
    const dirPath = path.join(notesRoot, folder);
    const files = readdirSync(dirPath).filter(
      (f) => f.endsWith('.md') || f.endsWith('.mdx') || f.endsWith('.typ')
    );

    for (const fileName of files) {
      const absPath = path.join(dirPath, fileName);
      const mtime = statSync(absPath).mtime.getTime();
      const relPath = `${folder}/${fileName}`;
      const ext = path.extname(fileName).slice(1) as NoteKind;
      const defaultTitle = fileName.replace(/\.(md|mdx|typ)$/, '');

      if (ext === 'typ') {
        const compiled = await compileTypstFile(absPath);
        const textFallback = stripExcerpt(compiled.html);
        entries.push({
          path: relPath,
          folder,
          fileName,
          kind: 'typ',
          absPath,
          meta: {
            title: compiled.meta.title || defaultTitle,
            desc: compiled.meta.desc || textFallback,
            date: compiled.meta.date || getFallbackDate(absPath, mtime),
            SpecTag: compiled.meta.SpecTag || folder,
          },
        });
      } else {
        const vfile = readSync(absPath);
        matter(vfile);
        const fm = (vfile.data.matter || {}) as Record<string, any>;
        entries.push({
          path: relPath,
          folder,
          fileName,
          kind: ext,
          absPath,
          meta: {
            title: fm.title || defaultTitle,
            desc: fm.desc || stripExcerpt(vfile.toString()),
            date: fm.date || getFallbackDate(absPath, mtime),
            SpecTag: fm.SpecTag || folder,
          },
        });
      }
    }
  }

  entries.sort((a, b) => {
    const ta = new Date(a.meta.date || '1970-01-01').getTime();
    const tb = new Date(b.meta.date || '1970-01-01').getTime();
    return tb - ta;
  });

  cachedNotes = entries;
  return entries;
}
