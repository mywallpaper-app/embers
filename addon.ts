import { defineAddon, section, setting } from '@mywallpaper/sdk'

export default defineAddon({
  id: 'rayandu924/embers',
  madeWithAi: true,
  systems: ['windows', 'linux'],
  places: ['layer', 'desktop'],
  pointer: 'observe',
  surface: {
    kind: 'shader',
    passes: [
      {
        shader: 'shaders/embers.wgsl',
        scale: 1,
        hdr: false,
        instances: 420,
        blend: 'alpha',
      },
    ],
    uniforms: [
      { from: 'number', setting: 'density' },
      { from: 'number', setting: 'riseSpeed' },
      { from: 'number', setting: 'sparkSize' },
      { from: 'number', setting: 'wind' },

      { from: 'bool', setting: 'depthBlur' },
      { from: 'number', setting: 'opacity' },
      { from: 'number', setting: 'glow' },
      { from: 'number', setting: 'flicker' },

      { from: 'listIndex', setting: 'cursorInteraction', values: ['none', 'parallax', 'repel'] },
      { from: 'number', setting: 'interactionStrength' },
      { from: 'number', setting: 'turbulence' },
      { from: 'const', value: 1729 },

      { from: 'color', setting: 'primaryColor', channel: 'r' },
      { from: 'color', setting: 'primaryColor', channel: 'g' },
      { from: 'color', setting: 'primaryColor', channel: 'b' },
      { from: 'const', value: 0 },

      { from: 'color', setting: 'secondaryColor', channel: 'r' },
      { from: 'color', setting: 'secondaryColor', channel: 'g' },
      { from: 'color', setting: 'secondaryColor', channel: 'b' },
      { from: 'const', value: 0 },
    ],
    audio: false,
    pointer: true,
    maxFps: 30,
  },
  settings: {
    sparks: section('sparks'),
    density: setting.number({ label: 'density', description: 'density.about', min: 10, max: 150, step: 5, integer: true, default: 75 }),
    riseSpeed: setting.number({ label: 'riseSpeed', description: 'riseSpeed.about', min: 0.2, max: 2.5, step: 0.1, default: 1.0 }),
    sparkSize: setting.number({ label: 'sparkSize', min: 0.4, max: 2.5, step: 0.1, default: 1.0 }),
    wind: setting.number({ label: 'wind', description: 'wind.about', min: -1, max: 1, step: 0.05, default: 0.1 }),
    turbulence: setting.number({ label: 'turbulence', description: 'turbulence.about', min: 0, max: 2, step: 0.1, default: 1.0 }),
    flicker: setting.number({ label: 'flicker', description: 'flicker.about', min: 0, max: 1, step: 0.05, default: 0.65 }),

    optics: section('optics'),
    depthBlur: setting.boolean({ label: 'depthBlur', description: 'depthBlur.about', default: true }),
    opacity: setting.number({ label: 'opacity', min: 0.1, max: 1, step: 0.05, default: 0.9 }),
    glow: setting.number({ label: 'glow', min: 0, max: 1.5, step: 0.1, default: 1.0 }),
    primaryColor: setting.color({ label: 'primaryColor', default: '#ffae38' }),
    secondaryColor: setting.color({ label: 'secondaryColor', default: '#ff521b' }),

    interaction: section('interaction'),
    cursorInteraction: setting.list({ label: 'cursorInteraction', description: 'cursorInteraction.about', options: ['parallax', 'repel', 'none'], default: 'parallax' }),
    interactionStrength: setting.number({ label: 'interactionStrength', min: 0, max: 1, step: 0.1, default: 0.5 }),
  },
})
