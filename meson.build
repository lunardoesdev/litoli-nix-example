project('MyRaylibProject', 'c', 'cpp',
  version: '1.0.0',
  meson_version: '>=1.3.0',
  default_options: [
    'warning_level=3',
  ],
)

raylib_dep = dependency('raylib')

executable('MyRaylibProject',
  'demo.c',
  dependencies: [raylib_dep],
  install: true,
)
