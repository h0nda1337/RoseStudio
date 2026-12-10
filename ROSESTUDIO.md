# RoseStudio

RoseStudio is an experimental, independent fork of [rbx-native](https://github.com/chteau/rbx-native), focused on offline place editing, software rendering, and agent-assisted workflows. It is not affiliated with or endorsed by Roblox Corporation.

## Attribution

The original project is copyright (c) 2026 chteau and is distributed under the MIT license. Preserve the upstream `LICENSE`, Git history, and third-party notices. Do not redistribute proprietary Roblox executables, credentials, or assets.

## First milestone: reproducible Linux baseline

- Build the unmodified upstream editor (`rbxstudio`), viewer (`rbxview`), and parser CLI with Rust 1.96 or later, using the locked dependency graph.
- Use a minimal synthetic XML place fixture containing a few primitive parts; no downloaded assets or account credentials.
- Verify local file inspection, screenshot generation, and a save/reopen round trip with networking disabled.
- Test Mesa software Vulkan (lavapipe) and, where supported, OpenGL software rendering (llvmpipe). Record the adapter, renderer, driver, and failures. Do not assume that the GPUI editor and the wgpu viewport support the same backends.
- Publish Linux test artifacts through GitHub Actions, with license notices and no upstream release credentials.

## Next milestones

1. Independent product identity and settings namespace; keep upstream crate names until a migration is justified.
2. Container-friendly screenshot and inspection commands, reusing `rbx_viewer` and `rbx_parser_cli`.
3. Deterministic local edits with explicit input/output files, dry-run support, and round-trip validation.
4. Agent integration through local, permission-scoped interfaces; do not enable network services by default.
5. Cross-platform packaging, regression tests, and documented compatibility limits.

## Development policy

Keep `dev` as the upstream-compatible baseline while experimental work lands on feature branches. Verify inherited workflows and update endpoints before publishing independent builds. Keep account-dependent functionality optional. Document unsupported Roblox APIs, missing external assets, and renderer limitations rather than claiming full compatibility.

## Status

Planning and source inspection only. No RoseStudio-specific executable has been built or validated yet.
