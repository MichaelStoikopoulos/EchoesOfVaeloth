# Echoes of Vaeloth development

Read [the GDD](docs/Echoes-of-Vaeloth-GDD.md) before starting gameplay or content changes. Treat draft values as tuning suggestions. Keep the requested milestone small and flag design conflicts.

- Use Godot 4 Standard, GDScript and Forward+ with a Compatibility fallback. Preserve F5 startup via main.tscn.
- Keep generated geometry and materials in art/. Use original work or free assets licensed for commercial use and redistribution. Document the source and license.
- Keep device input in command sources. Fighter simulation consumes world-space movement, aim and attack commands on physics ticks. Keep player slots, hero state and controller IDs separate for future three-player co-op.
- Expose balance settings in the Inspector. Keep runtime health and timers per fighter.
- Commit script .uid sidecars. Exclude .godot/, exports and local credentials.
- Run the README checks after changes, extend tests for behavior changes and report any untested devices.
- After validation, commit the completed task changes and push to origin/main without a separate confirmation unless the user specifies otherwise. Verify the remote commit and never force-push.
