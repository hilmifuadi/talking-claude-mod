import { test, expect } from 'claude-code/testing'
import { speakable, parseArgs } from './hooks/register'

test('speakable drops code, links, tables and markdown', async () => {
  expect(speakable('**Hi** [docs](https://x.y)\n```js\nfoo()\n```\n| a | b |\nbye')).toBe('Hi docs bye')
})

test('args split into voice and style', async () => {
  expect(parseArgs('spongebob, cheerful [and] loud')).toEqual({ who: 'spongebob', style: 'cheerful and loud' })
  expect(parseArgs('')).toEqual({ who: '', style: '' })
  expect(parseArgs(', angry')).toEqual({ who: '', style: 'angry' })
})

test('long answers are spoken up to the marker, or to a full sentence', async () => {
  expect(speakable('All good.\n\n**Details below:**\n- very long')).toBe('All good. Details below:')
  expect(speakable('One sentence. '.repeat(100)).endsWith('sentence.')).toBe(true)
  expect(speakable('One sentence. '.repeat(100)).length <= 600).toBe(true)
})
