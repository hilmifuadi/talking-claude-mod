import type { Register } from 'claude-code'

const MAX = 600 // only this much is read aloud

// a line of its own that ends the spoken part of a long answer
const MARKER = /^[*_ ]*(details below|detailnya di bawah|lengkapnya di bawah)[:*_ ]*$/im

export const RULE = `# Talk mode
Your final answer is read aloud, up to ${MAX} characters. If the whole answer fits in ${MAX - 100} characters, just write it. If it must be longer, start with a spoken summary of at most ${MAX - 100} characters in plain sentences (no code, tables, links or lists), then a line containing only "Details below:" ("Detailnya di bawah:" when answering in Indonesian), then the details.`

// over the limit, stop at the last finished sentence instead of mid-word
const clip = (text: string) => {
  if (text.length <= MAX) return text
  const head = text.slice(0, MAX)
  const end = Math.max(...['. ', '! ', '? '].map(p => head.lastIndexOf(p)))
  return head.slice(0, end > 0 ? end + 1 : head.lastIndexOf(' '))
}

const strip = (md: string) =>
  md
    .replace(/```[\s\S]*?(```|$)/g, ' ')
    .replace(/^\s*(\|.*|Sources:[\s\S]*)$/gm, ' ')
    .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/https?:\/\/\S+/g, ' ')
    .replace(/[*`#>_~]/g, '')
    .replace(/\s+/g, ' ')
    .trim()

export const speakable = (md: string) => {
  const mark = MARKER.exec(md)
  return clip(strip(mark ? md.slice(0, mark.index + mark[0].length) : md))
}

// "<preset | voice id | name>, <style>", both parts optional
export const parseArgs = (args: string) => {
  const [head = '', ...rest] = args.split(',')
  return { who: head.trim(), style: rest.join(',').replace(/[[\]]/g, '').trim() }
}

const ps = (root: string) => ['powershell', '-NoProfile', '-NonInteractive', '-File', `${root}/speak.ps1`]

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      name: 'talk',
      description: 'Read answers aloud: pick a preset or voice name, a speaking style, or off',
      argumentHint: '[off | 1-9 | voice name or id], [style]',
    })
    return next(e)
  })

  on('command.run', { command: 'talk' }, async ($, e) => {
    const { who, style } = parseArgs(e.args)
    if (who.toLowerCase() === 'off') {
      await $.store.set('on', false)
      return { text: 'Voice off.' }
    }

    // speak.ps1 turns a preset number or a name into a voice id
    const r = await $.process.run([...ps($.plugin.root), '-Resolve'], { stdin: who || '0', timeoutMs: 30_000 })
    if (r.exitCode !== 0) return { text: `Could not pick that voice: ${r.stderr.trim().slice(0, 200)}` }
    const [voice = '', label = ''] = r.stdout.trim().split('|')

    // off until asked: answers leave the machine for Fish Audio
    await $.store.set('on', true)
    await $.store.set('voice', voice)
    await $.store.set('style', style)
    return { text: `Voice on: ${label}${style ? `, style: ${style}` : ''}. Answers are sent to Fish Audio.` }
  })

  // the rule is in the system prompt only while the voice is on
  on('prompt.compose', async ($, e, next) => {
    const composed = await next(e)
    if ((await $.store.get('on')) !== true) return composed
    return { sections: [...composed.sections, { id: 'talking-claude-mod:rule', text: RULE, scope: 'session' as const }] }
  })

  on('turn.complete', async ($, e, next) => {
    const text = speakable(e.answer)
    if (e.agentId === undefined && !e.isAborted && text && (await $.store.get('on')) === true) {
      const env = {
        TALK_VOICE: String((await $.store.get('voice')) ?? ''),
        TALK_STYLE: String((await $.store.get('style')) ?? ''),
      }
      // not awaited, so the turn does not wait for the audio
      void $.process
        .run(ps($.plugin.root), { stdin: text, env, timeoutMs: 120_000 })
        .then(r => r.exitCode !== 0 && $.ui.toast(`talk: ${r.stderr.trim().slice(0, 200)}`))
        .catch(err => $.ui.toast(`talk: ${String(err).slice(0, 200)}`))
    }
    return next(e)
  })
}
