# Deep Modules

From "A Philosophy of Software Design":

**Deep module** = small interface + lots of implementation

```markdown
<!-- prettier-ignore-start -->
┌─────────────────────┐
│   Small Interface   │  ← Few methods, simple params
├─────────────────────┤
│                     │
│                     │
│  Deep Implementation│  ← Complex logic hidden
│                     │
│                     │
└─────────────────────┘
<!-- prettier-ignore-end -->
```

**Shallow module** = large interface + little implementation (avoid)

```markdown
<!-- prettier-ignore-start -->
┌─────────────────────────────────┐
│       Large Interface           │  ← Many methods, complex params
├─────────────────────────────────┤
│  Thin Implementation            │  ← Just passes through
└─────────────────────────────────┘
<!-- prettier-ignore-end -->
```

When designing interfaces, ask:

- Can I reduce the number of methods?
- Can I simplify the parameters?
- Can I hide more complexity inside?
