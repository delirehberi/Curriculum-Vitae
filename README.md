# Curriculum-Vitae
[![Build Status](https://travis-ci.com/microgenius/Curriculum-Vitae.svg?branch=master)](https://travis-ci.com/microgenius/Curriculum-Vitae)

[**You can reach my updated CV from the latest release on github**](https://github.com/delirehberi/Curriculum-Vitae/releases)

### Versions

- `resume-ai.tex`: Forward Deployed / AI engineer roles
- `resume-php.tex`: PHP / Symfony backend roles
- `resume-ts.tex`: TypeScript full-stack roles

Job history, projects and community are shared in `common/`.

### Build

`make verify` builds all three into `build/` and checks that each is two pages.

### Preview

`make dev VARIANT=php` rebuilds one version on every change (`ai` by default).
