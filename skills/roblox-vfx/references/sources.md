# VFX references

Checked 2026-12-27. Revisit the engine docs and remeasure budgets when device targets or content change.

- [Particle emitter guide](https://create.roblox.com/docs/effects/particle-emitters) and [ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter) cover spawn origin, flipbook padding, emission, scaling time, clearing and fill cost.
- [Beam](https://create.roblox.com/docs/reference/engine/classes/Beam), [beam setup](https://create.roblox.com/docs/effects/beams), [Trail](https://create.roblox.com/docs/reference/engine/classes/Trail) and [trail setup](https://create.roblox.com/docs/effects/trails) describe endpoints, segment resolution, motion and clearing.
- [Light sources](https://create.roblox.com/docs/effects/light-sources), [TweenBase](https://create.roblox.com/docs/reference/engine/classes/TweenBase) and [performance guidance](https://create.roblox.com/docs/performance-optimization/improve) cover lighting, cancellation and profiling.
- [Client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary) explains why shared effects need server checks. [ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider) describes asynchronous readiness and per-asset outcomes.
- A [DevForum first-emission report](https://devforum.roblox.com/t/particleemitteremit-doesnt-emit-at-the-very-first-time-but-emits-normally-after-that/4062803) motivates the cold-versus-warm test. The thread does not establish a universal cause or reliable delay.
